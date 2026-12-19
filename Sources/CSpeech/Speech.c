#include "Speech.h"
#include "vendor/c-api.h"
#include <stdlib.h>
#include <string.h>
#include <stdio.h>
#define PRE_SAMPLES 38400
#define TAIL_SAMPLES 19200
struct SWEngine {
    const SherpaOnnxOnlineRecognizer *recognizer;
    const SherpaOnnxOnlineStream *stream;
    const SherpaOnnxVoiceActivityDetector *vad;
    float ring[PRE_SAMPLES];
    int head, size, active, tail, endpoint;
    int64_t fed;
    char *text;
};
static char *file_path(const char *dir, const char *name) {
    size_t n=strlen(dir)+strlen(name)+2; char *p=malloc(n);
    if(p) snprintf(p,n,"%s/%s",dir,name); return p;
}
SWEngine *sw_create(const char *dir,const char *vad_path,const char *hotwords,int use_vad) {
    SWEngine *e=calloc(1,sizeof(*e)); if(!e) return NULL;
    char *encoder=file_path(dir,"encoder.int8.onnx"), *decoder=file_path(dir,"decoder.onnx"),
         *joiner=file_path(dir,"joiner.int8.onnx"), *tokens=file_path(dir,"tokens.txt"), *bpe=file_path(dir,"bpe.vocab");
    if(!encoder||!decoder||!joiner||!tokens||!bpe) goto cleanup;
    SherpaOnnxOnlineRecognizerConfig c={0};
    c.feat_config.sample_rate=16000; c.feat_config.feature_dim=80;
    c.model_config.transducer.encoder=encoder; c.model_config.transducer.decoder=decoder;
    c.model_config.transducer.joiner=joiner; c.model_config.tokens=tokens;
    c.model_config.modeling_unit="bpe"; c.model_config.bpe_vocab=bpe;
    c.model_config.provider="cpu"; c.model_config.num_threads=1;
    c.decoding_method="modified_beam_search"; c.max_active_paths=4;
    c.enable_endpoint=1; c.rule1_min_trailing_silence=2; c.rule2_min_trailing_silence=.6;
    c.rule3_min_utterance_length=10; c.hotwords_score=3;
    c.hotwords_buf=hotwords; c.hotwords_buf_size=(int32_t)strlen(hotwords);
    e->recognizer=SherpaOnnxCreateOnlineRecognizer(&c);
    if(!e->recognizer) goto cleanup;
    e->stream=SherpaOnnxCreateOnlineStream(e->recognizer);
    if(!e->stream) goto cleanup;
    if(use_vad) {
        SherpaOnnxVadModelConfig v={0}; v.sample_rate=16000; v.num_threads=1; v.provider="cpu";
        v.silero_vad.model=vad_path; v.silero_vad.threshold=.35;
        v.silero_vad.min_silence_duration=.25; v.silero_vad.min_speech_duration=.064;
        v.silero_vad.max_speech_duration=20; v.silero_vad.window_size=512;
        e->vad=SherpaOnnxCreateVoiceActivityDetector(&v,30);
        if(!e->vad) goto cleanup;
    }
    e->text=strdup("");
cleanup:
    free(encoder); free(decoder); free(joiner); free(tokens); free(bpe);
    if(!e->recognizer||!e->stream||(use_vad&&!e->vad)||!e->text){sw_destroy(e);return NULL;}
    return e;
}
void sw_destroy(SWEngine *e) {
    if(!e)return;
    if(e->vad)SherpaOnnxDestroyVoiceActivityDetector(e->vad);
    if(e->stream)SherpaOnnxDestroyOnlineStream(e->stream);
    if(e->recognizer)SherpaOnnxDestroyOnlineRecognizer(e->recognizer);
    free(e->text);free(e);
}
static void feed(SWEngine *e,const float *p,int n){
    if(n<=0)return; e->fed+=n;
    SherpaOnnxOnlineStreamAcceptWaveform(e->stream,16000,p,n);
}
const char *sw_accept(SWEngine *e,const float *p,int32_t n) {
    if(!e||n<=0)return "";
    e->endpoint=0;
    if(!e->vad)feed(e,p,n);
    else {
        for(int i=0;i<n;i++){e->ring[e->head]=p[i];e->head=(e->head+1)%PRE_SAMPLES;if(e->size<PRE_SAMPLES)e->size++;}
        SherpaOnnxVoiceActivityDetectorAcceptWaveform(e->vad,p,n);
        int voice=SherpaOnnxVoiceActivityDetectorDetected(e->vad);
        while(!SherpaOnnxVoiceActivityDetectorEmpty(e->vad))SherpaOnnxVoiceActivityDetectorPop(e->vad);
        if(voice){
            if(!e->active){
                int start=(e->head-e->size+PRE_SAMPLES)%PRE_SAMPLES;
                int first=PRE_SAMPLES-start; if(first>e->size)first=e->size;
                feed(e,e->ring+start,first);feed(e,e->ring,e->size-first);
            } else feed(e,p,n);
            e->active=1;e->tail=TAIL_SAMPLES;e->size=0;
        } else if(e->active){feed(e,p,n);e->size=0;e->tail-=n;if(e->tail<=0)e->active=0;}
        else return e->text;
    }
    while(SherpaOnnxIsOnlineStreamReady(e->recognizer,e->stream))SherpaOnnxDecodeOnlineStream(e->recognizer,e->stream);
    const SherpaOnnxOnlineRecognizerResult *r=SherpaOnnxGetOnlineStreamResult(e->recognizer,e->stream);
    if(r){char *next=strdup(r->text?r->text:"");if(next){free(e->text);e->text=next;}SherpaOnnxDestroyOnlineRecognizerResult(r);}
    e->endpoint=SherpaOnnxOnlineStreamIsEndpoint(e->recognizer,e->stream);
    return e->text;
}
int sw_endpoint(SWEngine *e){return e?e->endpoint:0;}
void sw_reset_segment(SWEngine *e){if(!e)return;SherpaOnnxOnlineStreamReset(e->recognizer,e->stream);e->endpoint=0;free(e->text);e->text=strdup("");}
int64_t sw_fed_samples(SWEngine *e){return e?e->fed:0;}
const char *sw_runtime_version(void){return SherpaOnnxGetOnnxruntimeVersionStr();}
void sw_restart(SWEngine *e){
    if(!e)return;
    if(e->stream)SherpaOnnxDestroyOnlineStream(e->stream);
    e->stream=SherpaOnnxCreateOnlineStream(e->recognizer);
    if(e->vad)SherpaOnnxVoiceActivityDetectorReset(e->vad);
    e->head=e->size=e->active=e->tail=e->endpoint=0;e->fed=0;
    free(e->text);e->text=strdup("");
}
