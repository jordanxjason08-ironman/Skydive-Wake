using System.Runtime.InteropServices;
using SkydiveWake.Core;
namespace SkydiveWake.Windows;
internal sealed class Speech : IDisposable {
    IntPtr handle;
    [DllImport("SpeechBridge",CallingConvention=CallingConvention.Cdecl)] static extern IntPtr sw_create([MarshalAs(UnmanagedType.LPUTF8Str)]string model,[MarshalAs(UnmanagedType.LPUTF8Str)]string vad,[MarshalAs(UnmanagedType.LPUTF8Str)]string hotwords,int useVad);
    [DllImport("SpeechBridge",CallingConvention=CallingConvention.Cdecl)] static extern void sw_destroy(IntPtr p);
    [DllImport("SpeechBridge",CallingConvention=CallingConvention.Cdecl)] static extern IntPtr sw_accept(IntPtr p,float[] samples,int n);
    [DllImport("SpeechBridge",CallingConvention=CallingConvention.Cdecl)] static extern int sw_endpoint(IntPtr p);
    [DllImport("SpeechBridge",CallingConvention=CallingConvention.Cdecl)] static extern void sw_reset_segment(IntPtr p);
    [DllImport("SpeechBridge",CallingConvention=CallingConvention.Cdecl)] static extern IntPtr sw_runtime_version();
    public Speech(string phrase,bool vad=true){var dir=Path.Combine(AppContext.BaseDirectory,"Models");handle=sw_create(dir,Path.Combine(dir,"silero_vad.onnx"),Policy.Hotwords(phrase),vad?1:0);if(handle==IntPtr.Zero)throw new IOException("本地识别器无法加载，请重新安装完整安装包，保留Models目录和DLL文件。");}
    public string Accept(float[] values)=>Marshal.PtrToStringUTF8(sw_accept(handle,values,values.Length))??"";
    public bool IsEndpoint=>sw_endpoint(handle)!=0;
    public void Reset()=>sw_reset_segment(handle);
    public static string Runtime=>Marshal.PtrToStringUTF8(sw_runtime_version())??"unknown";
    public void Dispose(){if(handle!=IntPtr.Zero){sw_destroy(handle);handle=IntPtr.Zero;}}
    public static string Replay(string path,string phrase){
        using var file=File.OpenRead(path);using var r=new BinaryReader(file);if(new string(r.ReadChars(4))!="RIFF")throw new IOException("Replay requires PCM WAV");r.ReadInt32();if(new string(r.ReadChars(4))!="WAVE")throw new IOException("Not WAVE");int rate=0,channels=0,bits=0,format=0;byte[]? audio=null;
        while(file.Position+8<=file.Length){var id=new string(r.ReadChars(4));int size=r.ReadInt32();if(size<0||size>file.Length-file.Position)throw new IOException("Invalid WAV chunk");var data=r.ReadBytes(size);if((size&1)!=0)r.ReadByte();if(id=="fmt "){format=BitConverter.ToInt16(data,0);channels=BitConverter.ToInt16(data,2);rate=BitConverter.ToInt32(data,4);bits=BitConverter.ToInt16(data,14);}if(id=="data")audio=data;}
        if(format!=1||rate!=16000||channels!=1||bits!=16||audio==null)throw new IOException("Replay requires mono16k PCM16");
        using var speech=new Speech(phrase,false);var matcher=new Matcher(phrase);int matches=0;string last="";
        for(int p=0;p<audio.Length;p+=2560){var n=Math.Min(2560,audio.Length-p)/2;var samples=new float[n];for(int i=0;i<n;i++)samples[i]=BitConverter.ToInt16(audio,p+i*2)/32768f;last=speech.Accept(samples);matches+=matcher.Observe(last);if(speech.IsEndpoint){matcher.End(last);speech.Reset();}}
        var silence=new float[1280];for(int i=0;i<20;i++){last=speech.Accept(silence);matches+=matcher.Observe(last);if(speech.IsEndpoint){matcher.End(last);speech.Reset();}}
        return System.Text.Json.JsonSerializer.Serialize(new{wake_count=matches,decoder_hotwords=Policy.Hotwords(phrase),runtime=Runtime,microphone_opened=false});
    }
}
