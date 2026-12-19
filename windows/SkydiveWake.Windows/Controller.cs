using System.Diagnostics;
using System.Windows.Threading;
using SkydiveWake.Core;
namespace SkydiveWake.Windows;
internal sealed class Controller : IAsyncDisposable {
    readonly Dispatcher dispatcher;readonly SettingsStore store;readonly SemaphoreSlim gate=new(1,1);readonly DispatcherTimer timer;
    public AutomationClient Automation {get;}=new();
    AudioListener? audio;int generation;bool wanted,testing,suspended,closing;DateTime testDeadline;
    public Settings Settings {get;private set;}
    public string Status {get;private set;}="已暂停";public string Detail {get;private set;}="设置唤醒词并绑定Skydive后开始待命。";
    public string Transcript {get;private set;}="";public bool TestHit {get;private set;}public bool Testing=>testing;public bool Running=>wanted;
    public event Action? Changed;
    public Controller(Dispatcher dispatcher,SettingsStore store,Settings settings){this.dispatcher=dispatcher;this.store=store;Settings=settings;timer=new DispatcherTimer{Interval=TimeSpan.FromSeconds(3)};timer.Tick+=async(_,_)=>await Tick();timer.Start();}
    void Set(string title,string detail){if(Status==title&&Detail==detail)return;Status=title;Detail=detail;Changed?.Invoke();}
    static string Explain(Exception e)=>(e is UnauthorizedAccessException||e.HResult==unchecked((int)0x80070005))?"麦克风访问被拒绝，请在Windows设置→隐私和安全性→麦克风中允许桌面应用访问。":e is IOException or ArgumentException?e.Message:"本地识别或设备无法启动，请确认完整安装包和麦克风可用后重试。";
    async Task StopAudio(){generation++;var old=audio;audio=null;if(old!=null)await old.DisposeAsync();}
    async Task StartAudio(){if(audio!=null)return;int id=++generation;var next=new AudioListener(Settings,(text,hit)=>dispatcher.BeginInvoke(new Action(()=>{if(id!=generation||closing)return;if(testing){Transcript=text;TestHit|=hit;Changed?.Invoke();}else if(hit)_=Wake();})),e=>dispatcher.BeginInvoke(new Action(()=>{if(id==generation)_=Fail(e);})));audio=next;try{await next.Start(Settings);}catch{await StopAudio();throw;}}
    async Task Fail(Exception e){await gate.WaitAsync();try{wanted=testing=false;await StopAudio();Transcript="";Set("需要处理",Explain(e));}finally{gate.Release();}}
    public async Task Save(Settings s){await gate.WaitAsync();try{s=s.Validated();store.Save(s);Settings=s;await StopAudio();Transcript="";TestHit=false;testing=false;Set("已保存",wanted?"新唤醒词已保存，正在重新检查待命状态。":"关闭设置窗口后程序仍在托盘。点击开始待命后监听。");}catch(Exception e){Set("设置未保存",e is IOException?"无法写入设置文件，请检查用户目录权限；输入内容已保留。":Explain(e));throw;}finally{gate.Release();}await Tick();}
    public async Task Toggle(){await gate.WaitAsync();try{testing=false;Transcript="";wanted=!wanted;if(!wanted){await StopAudio();Set("已暂停","本地麦克风已停止，可从托盘继续。");}}finally{gate.Release();}if(wanted)await Tick();}
    public async Task Test(){await gate.WaitAsync();try{if(testing){testing=false;await StopAudio();Transcript="";Set("测试已结束","正在恢复原先的待命状态。");}else{await StopAudio();testing=true;Transcript="";TestHit=false;testDeadline=DateTime.UtcNow.AddSeconds(15);Set("测试中","请说出保存的唤醒词。15秒后结束，本次不会操作Skydive。");await StartAudio();}}catch(Exception e){testing=false;await StopAudio();Set("需要处理",Explain(e));}finally{gate.Release();}if(!testing)await Tick();}
    public async Task Suspend(bool value){await gate.WaitAsync();try{suspended=value;if(value){testing=false;Transcript="";await StopAudio();Set("系统已暂停采集","睡眠或锁屏期间不采集麦克风，恢复后按原状态继续。");}}finally{gate.Release();}if(!value)await Tick();}
    async Task Tick(){if(closing||!await gate.WaitAsync(0))return;try{
        if(suspended)return;if(testing){if(DateTime.UtcNow<testDeadline)return;testing=false;Transcript="";await StopAudio();Set("测试已结束","已清除临时识别文字。");}
        if(!wanted)return;var reply=await Automation.Ask(new("probe",Settings));if(reply.Error!=null)throw new IOException(reply.Error);var p=reply.Probe!;
        if(Policy.ShouldListen(p.State)){if(audio!=null&&Settings.MicrophoneId.Length==0&&audio.DefaultDeviceChanged)await StopAudio();await StartAudio();Set("正在待命",p.Detail);}else{await StopAudio();Set(p.State==SessionKind.Active?"Skydive使用中":"需要处理",p.Detail);}
    }catch(Exception e){wanted=false;testing=false;await StopAudio();Set("需要处理",Explain(e));}finally{gate.Release();}}
    async Task Wake(){if(closing||!await gate.WaitAsync(0))return;try{
        if(!wanted||testing||suspended)return;var r=await Automation.Ask(new("probe",Settings));if(r.Error!=null)throw new IOException(r.Error);var action=Policy.Action(r.Probe!.State);if(action==WakeAction.None)return;
        await StopAudio();Set("听到了","正在开启Skydive语音…");if(action==WakeAction.Open)Launcher.Open();bool invoked=false;var clock=Stopwatch.StartNew();
        while(clock.Elapsed<TimeSpan.FromSeconds(8)){
            var p=await Automation.Ask(new("probe",Settings));if(p.Error!=null)throw new IOException(p.Error);
            if(p.Probe!.State==SessionKind.Active){Set("Skydive使用中","已确认绑定的语音会话控件，本地麦克风已释放。");return;}
            if(p.Probe.State==SessionKind.Typing&&!invoked){var v=await Automation.Ask(new("voice",Settings));if(v.Error!=null)throw new IOException(v.Error);invoked=true;}
            await Task.Delay(400);
        }
        throw new IOException("未能确认Skydive进入语音。请检查按钮绑定；若窗口未打开，请确认Skydive的打开快捷键为Ctrl+Shift+Space。没有重复点击按钮。");
    }catch(Exception e){wanted=false;await StopAudio();Set("需要处理",Explain(e));}finally{gate.Release();}}
    public async ValueTask DisposeAsync(){closing=true;timer.Stop();await gate.WaitAsync();try{wanted=testing=false;Transcript="";await StopAudio();Automation.Dispose();}finally{gate.Release();}}
}
