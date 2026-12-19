using System.Threading.Channels;
using NAudio.CoreAudioApi;
using NAudio.Wave;
using SkydiveWake.Core;
namespace SkydiveWake.Windows;
internal sealed class AudioListener : IAsyncDisposable {
    WasapiCapture? capture;MMDevice? device;Speech? speech;Task? worker;
    readonly Channel<float[]> queue=Channel.CreateBounded<float[]>(new BoundedChannelOptions(25){SingleReader=true,SingleWriter=true,FullMode=BoundedChannelFullMode.Wait});
    readonly Action<string,bool> report; readonly Action<Exception> failure;readonly string phrase;int stopped;bool failed;
    public AudioListener(Settings settings,Action<string,bool> report,Action<Exception> failure){this.phrase=settings.Phrase;this.report=report;this.failure=failure;}
    public async Task Start(Settings settings){
        speech=await Task.Run(()=>new Speech(settings.Phrase));
        try {
            using var devices=new MMDeviceEnumerator();device=settings.MicrophoneId.Length==0?devices.GetDefaultAudioEndpoint(DataFlow.Capture,Role.Multimedia):devices.GetDevice(settings.MicrophoneId);
            capture=new WasapiCapture(device,false,40);var resampler=new MonoResampler(capture.WaveFormat.SampleRate);var batch=new List<float>();
            capture.DataAvailable+=(_,e)=>{if(Volatile.Read(ref stopped)!=0)return;try{batch.AddRange(resampler.Push(ToMono(e.Buffer,e.BytesRecorded,capture.WaveFormat)));while(batch.Count>=1280){var block=batch.GetRange(0,1280).ToArray();batch.RemoveRange(0,1280);if(!queue.Writer.TryWrite(block))throw new IOException("识别队列持续拥堵，已停止采集。请关闭高负载程序后重新开始待命。");}}catch(Exception ex){Fail(ex);}};
            capture.RecordingStopped+=(_,e)=>{if(e.Exception!=null&&Volatile.Read(ref stopped)==0)Fail(new IOException("麦克风采集已断开，请重新选择输入设备后开始待命。",e.Exception));};
            worker=Task.Run(()=>Consume());capture.StartRecording();
        }catch{await DisposeAsync();throw;}
    }
    async Task Consume(){try{var matcher=new Matcher(phrase);await foreach(var block in queue.Reader.ReadAllAsync()){if(Volatile.Read(ref stopped)!=0)break;var text=speech!.Accept(block);int n=matcher.Observe(text);if(text.Length>0)report(text,n>0);if(speech.IsEndpoint){matcher.End(text);speech.Reset();}}}catch(Exception e){Fail(e);}}
    void Fail(Exception e){if(failed)return;failed=true;queue.Writer.TryComplete();failure(e);}
    static float[] ToMono(byte[] data,int length,WaveFormat f){
        bool ieee=f.Encoding==WaveFormatEncoding.IeeeFloat||(f is WaveFormatExtensible x&&x.SubFormat==new Guid("00000003-0000-0010-8000-00aa00389b71"));
        if((ieee&&f.BitsPerSample!=32)||(!ieee&&f.BitsPerSample is not(16 or 24 or 32)))throw new IOException("当前麦克风音频格式不受支持，请选择16/24/32位PCM或32位浮点输入设备。");
        int frame=f.BlockAlign,bytes=f.BitsPerSample/8;var result=new float[length/frame];for(int i=0;i<result.Length;i++){double sum=0;for(int c=0;c<f.Channels;c++){int p=i*frame+c*bytes;sum+=ieee?BitConverter.ToSingle(data,p):bytes switch{2=>BitConverter.ToInt16(data,p)/32768.0,3=>((data[p]|data[p+1]<<8|data[p+2]<<16)<<8>>8)/8388608.0,_=>BitConverter.ToInt32(data,p)/2147483648.0};}result[i]=(float)Math.Clamp(sum/f.Channels,-1,1);}return result;
    }
    public async ValueTask DisposeAsync(){if(Interlocked.Exchange(ref stopped,1)!=0)return;queue.Writer.TryComplete();if(capture!=null){try{capture.StopRecording();}catch{}capture.Dispose();capture=null;}if(worker!=null)await worker;speech?.Dispose();speech=null;device?.Dispose();device=null;}
    public bool DefaultDeviceChanged {get{using var e=new MMDeviceEnumerator();using var current=e.GetDefaultAudioEndpoint(DataFlow.Capture,Role.Multimedia);return device!=null&&current.ID!=device.ID;}}
    public static (string Id,string Name)[] Devices(){using var e=new MMDeviceEnumerator();var result=new List<(string,string)>{("","系统默认麦克风")};foreach(var d in e.EnumerateAudioEndPoints(DataFlow.Capture,DeviceState.Active)){using(d)result.Add((d.ID,d.FriendlyName));}return result.ToArray();}
}
