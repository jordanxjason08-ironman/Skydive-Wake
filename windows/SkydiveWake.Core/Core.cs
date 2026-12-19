using System.Text;
using System.Text.Json;
using System.Text.RegularExpressions;
namespace SkydiveWake.Core;
public enum SessionKind { Inactive, Typing, Active, Unknown }
public enum WakeAction { Open, EnterVoice, None }
public static class Policy {
    public static WakeAction Action(SessionKind state) => state switch { SessionKind.Inactive => WakeAction.Open, SessionKind.Typing => WakeAction.EnterVoice, _ => WakeAction.None };
    public static bool ShouldListen(SessionKind state) => state is SessionKind.Inactive or SessionKind.Typing;
    public static string Normalize(string value) => new(value.ToLowerInvariant().Where(c => c is >= 'a' and <= 'z' or >= '0' and <= '9' or >= '\u4e00' and <= '\u9fff').ToArray());
    public static string Hotwords(string phrase) { var words=Regex.Matches(phrase,"[A-Za-z]+").Select(m=>m.Value.ToUpperInvariant()).Distinct().ToArray();return words.Length==0?phrase.ToUpperInvariant():string.Join('\n',words); }
}
public sealed class Matcher(string phrase) {
    readonly string target=Policy.Normalize(phrase); string carry=""; int seen;
    public int Observe(string text) { if(target.Length==0)return 0;var s=carry+Policy.Normalize(text);int n=0,p=0;while((p=s.IndexOf(target,p,StringComparison.Ordinal))>=0){n++;p+=target.Length;}int added=Math.Max(0,n-seen);seen=Math.Max(seen,n);return added; }
    public void End(string text){var s=carry+Policy.Normalize(text);carry=s[^Math.Min(s.Length,Math.Max(0,target.Length-1))..];seen=0;}
}
public sealed record ControlBinding(string Name="",string AutomationId="") {
    public bool IsConfigured => Name.Length>0 || AutomationId.Length>0;
}
public sealed record Settings {
    public int Version {get;init;}=1;
    public string Phrase {get;init;}="\u5524\u9192 Skydive";
    public string MicrophoneId {get;init;}="";
    public bool ResumeOnLaunch {get;init;}
    public string TargetTitle {get;init;}="";
    public string TargetExecutable {get;init;}="";
    public ControlBinding VoiceButton {get;init;}=new();
    public ControlBinding ActiveControl {get;init;}=new();
    public Settings Validated(){
        var p=Phrase.Trim();if(p.Length==0)throw new ArgumentException("唤醒词没有填写，请输入中文或英文词句。");
        if(new System.Globalization.StringInfo(p).LengthInTextElements>40)throw new ArgumentException("唤醒词超过40个字符，请缩短后保存。");
        if(Policy.Normalize(p).Length==0)throw new ArgumentException("唤醒词需要包含中文、英文字母或数字。");
        if(Version!=1)throw new ArgumentException("设置版本不受支持，请保留原文件并使用匹配版本的程序。");
        return this with {Phrase=p};
    }
    public bool IsBound => TargetTitle.Length>0 && TargetExecutable.Length>0 && VoiceButton.IsConfigured && ActiveControl.IsConfigured;
}
public sealed class SettingsStore(string path) {
    public string PathName=>path;
    public Settings Load()=>File.Exists(path)?(JsonSerializer.Deserialize<Settings>(File.ReadAllText(path))??throw new IOException("设置文件为空，请先备份后重新配置。")).Validated():new();
    public void Save(Settings value){value=value.Validated();Directory.CreateDirectory(Path.GetDirectoryName(path)!);var temp=path+"."+Guid.NewGuid().ToString("N")+".tmp";try{File.WriteAllText(temp,JsonSerializer.Serialize(value,new JsonSerializerOptions{WriteIndented=true}),new UTF8Encoding(false));File.Move(temp,path,true);}finally{if(File.Exists(temp))File.Delete(temp);}}
}
public sealed record WindowInfo(long Handle,string Title,string Executable);
public sealed record ControlInfo(string Name,string AutomationId,bool CanInvoke);
public sealed record Probe(SessionKind State,string Detail);
public sealed record AutomationRequest(string Command,Settings Settings,long Handle=0);
public sealed record AutomationReply(Probe? Probe=null,WindowInfo[]? Windows=null,ControlInfo[]? Controls=null,string? Error=null);
// Stateful resampling retains the boundary sample between callbacks. No audio is written to disk.
public sealed class MonoResampler(int inputRate) {
    readonly List<float> pending=[];double position;
    public float[] Push(float[] samples){pending.AddRange(samples);var output=new List<float>();double step=inputRate/16000.0;while(position+1<pending.Count){int i=(int)position;double f=position-i;output.Add((float)(pending[i]*(1-f)+pending[i+1]*f));position+=step;}int used=Math.Min((int)position,pending.Count);pending.RemoveRange(0,used);position-=used;return output.ToArray();}
}
