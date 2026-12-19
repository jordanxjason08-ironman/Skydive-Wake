#ifndef SKYDIVE_WAKE_SPEECH_H
#define SKYDIVE_WAKE_SPEECH_H
#include <stdint.h>
typedef struct SWEngine SWEngine;
SWEngine *sw_create(const char *model_dir, const char *vad_path, const char *hotwords, int use_vad);
void sw_destroy(SWEngine *engine);
const char *sw_accept(SWEngine *engine, const float *samples, int32_t count);
int sw_endpoint(SWEngine *engine);
void sw_reset_segment(SWEngine *engine);
int64_t sw_fed_samples(SWEngine *engine);
const char *sw_runtime_version(void);
void sw_restart(SWEngine *engine);
#endif
