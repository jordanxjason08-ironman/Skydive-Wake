using System.Diagnostics;
using System.Runtime.InteropServices;
using System.Text;
using System.Text.Json;
using System.Windows.Automation;
using SkydiveWake.Core;
namespace SkydiveWake.Windows;
internal static class AutomationWorker {
    delegate bool EnumProc(IntPtr hwnd,IntPtr param);
    [DllImport("user32.dll")]static extern bool EnumWindows(EnumProc callback,IntPtr param);
    [DllImport("user32.dll")]static extern int GetWindowText(IntPtr h,StringBuilder b,int n);
    [DllImport("user32.dll")]static extern uint GetWindowThreadProcessId(IntPtr h,out uint pid);
    [DllImport("user32.dll")]static extern bool IsWindowVisible(IntPtr h);
    [DllImport("user32.dll")]static extern bool IsIconic(IntPtr h);
    public static WindowInfo[] Windows(){var list=new List<WindowInfo>();EnumWindows((h,_)=>{try{var b=new StringBuilder(512);GetWindowText(h,b,b.Capacity);if(b.Length==0)return true;GetWindowThreadProcessId(h,out var pid);using var p=Process.GetProcessById((int)pid);var exe=p.MainModule?.FileName;if(exe!=null&&IsWindowVisible(h))list.Add(new(h.ToInt64(),b.ToString(),exe));}catch{}return true;},IntPtr.Zero);return list.ToArray();}
    static AutomationElement? Target(Settings s){AutomationElement? found=null;bool inaccessible=false;EnumWindows((h,_)=>{bool candidate=false;try{var b=new StringBuilder(512);GetWindowText(h,b,b.Capacity);if(b.ToString()!=s.TargetTitle)return true;candidate=true;GetWindowThreadProcessId(h,out var pid);using var p=Process.GetProcessById((int)pid);var actual=p.MainModule?.FileName;if(actual==null){inaccessible=true;return true;}if(!string.Equals(actual,s.TargetExecutable,StringComparison.OrdinalIgnoreCase))return true;found=AutomationElement.FromHandle(h);return false;}catch{if(candidate)inaccessible=true;return true;}},IntPtr.Zero);if(found==null&&inaccessible)throw new UnauthorizedAccessException();return found;}
    static List<AutomationElement> Nodes(AutomationElement root){var nodes=new List<AutomationElement>();var stack=new Stack<AutomationElement>();stack.Push(root);var clock=Stopwatch.StartNew();while(stack.Count>0&&nodes.Count<200&&clock.ElapsedMilliseconds<250){var n=stack.Pop();nodes.Add(n);var children=n.FindAll(TreeScope.Children,Condition.TrueCondition);for(int i=Math.Min(children.Count,100)-1;i>=0;i--)stack.Push(children[i]);}return nodes;}
    static bool Matches(AutomationElement e,ControlBinding b)=>b.IsConfigured&&(b.AutomationId.Length==0||e.Current.AutomationId==b.AutomationId)&&(b.Name.Length==0||e.Current.Name==b.Name);
    static Probe State(List<AutomationElement> nodes,Settings s,bool offscreen){
        if(nodes.Any(n=>Matches(n,s.ActiveControl)))return new(SessionKind.Active,"已检测到绑定的语音会话控件，本地麦克风已释放。");
        var starts=nodes.Where(n=>Matches(n,s.VoiceButton)).ToArray();if(starts.Length==1&&starts[0].Current.IsEnabled&&starts[0].TryGetCurrentPattern(InvokePattern.Pattern,out _)){if(offscreen)return new(SessionKind.Inactive,"已确认打字窗口收起，继续监听唤醒词。");if(!starts[0].Current.IsOffscreen)return new(SessionKind.Typing,"打字模式：继续监听唤醒词。");}
        return new(SessionKind.Unknown,"Skydive控件状态未确认，已停止采集。请检查窗口和按钮绑定。");
    }
    public static AutomationReply Handle(AutomationRequest r){try{
        if(r.Command=="windows")return new(Windows:Windows());
        if(r.Command=="controls")return new(Controls:Nodes(AutomationElement.FromHandle(new IntPtr(r.Handle))).Select(n=>new ControlInfo(n.Current.Name,n.Current.AutomationId,n.TryGetCurrentPattern(InvokePattern.Pattern,out _))).Where(n=>n.Name.Length>0||n.AutomationId.Length>0).Distinct().ToArray());
        if(!r.Settings.IsBound)return new(Probe:new(SessionKind.Unknown,"尚未绑定Skydive窗口及语音控件，请打开设置完成绑定。"));
        if(!File.Exists(r.Settings.TargetExecutable))return new(Probe:new(SessionKind.Unknown,"绑定的Skydive程序已移动、更新或卸载，请重新绑定。没有发送打开快捷键。"));
        var target=Target(r.Settings);if(target==null)return new(Probe:new(SessionKind.Inactive,"Skydive窗口未显示，等待唤醒词。"));
        var nodes=Nodes(target);var p=State(nodes,r.Settings,target.Current.IsOffscreen||IsIconic(new IntPtr(target.Current.NativeWindowHandle))||!IsWindowVisible(new IntPtr(target.Current.NativeWindowHandle)));
        if(r.Command=="voice"&&p.State==SessionKind.Typing){var e=nodes.Single(n=>Matches(n,r.Settings.VoiceButton));((InvokePattern)e.GetCurrentPattern(InvokePattern.Pattern)).Invoke();return new(Probe:new(SessionKind.Unknown,"已点击绑定的语音按钮，正在等待会话控件确认。"));}
        return new(Probe:p);
    }catch(Exception e) when(e is not OutOfMemoryException){return new(Error:"无法读取绑定的应用控件。请确认Skydive未以管理员权限运行，重新打开后再试。");}}
    public static int Run(){string? line;while((line=Console.ReadLine())!=null){try{var r=JsonSerializer.Deserialize<AutomationRequest>(line)!;Console.WriteLine(JsonSerializer.Serialize(Handle(r)));}catch{Console.WriteLine(JsonSerializer.Serialize(new AutomationReply(Error:"控件检查请求无效，请重启本工具。")));}Console.Out.Flush();}return 0;}
}
internal sealed class AutomationClient : IDisposable {
    Process? worker;readonly SemaphoreSlim gate=new(1,1);
    public async Task<AutomationReply> Ask(AutomationRequest r){await gate.WaitAsync();try{
        if(worker==null||worker.HasExited){worker?.Dispose();worker=Process.Start(new ProcessStartInfo(Environment.ProcessPath!,"--automation-worker"){UseShellExecute=false,RedirectStandardInput=true,RedirectStandardOutput=true,CreateNoWindow=true,StandardInputEncoding=new UTF8Encoding(false),StandardOutputEncoding=Encoding.UTF8})??throw new IOException("Cannot start automation worker");}
        await worker.StandardInput.WriteLineAsync(JsonSerializer.Serialize(r));await worker.StandardInput.FlushAsync();var line=await worker.StandardOutput.ReadLineAsync().WaitAsync(TimeSpan.FromSeconds(2));return JsonSerializer.Deserialize<AutomationReply>(line??throw new IOException("Worker exited"))!;
    }catch(Exception e) when(e is not OutOfMemoryException){Kill();return new(Error:"应用界面检查超时或不可访问，已暂停自动操作。请确认Skydive运行正常后重新开始待命。");}finally{gate.Release();}}
    void Kill(){if(worker!=null){try{if(!worker.HasExited)worker.Kill(true);}catch{}worker.Dispose();worker=null;}}
    public void Dispose()=>Kill();
}
internal static class Launcher {
    [DllImport("user32.dll")]static extern void keybd_event(byte key,byte scan,uint flags,UIntPtr extra);
    [DllImport("user32.dll")]static extern short GetAsyncKeyState(int key);
    public static void Open(){byte[] keys=[0x11,0x10,0x20];if(new[]{0x10,0x11,0x12,0x5b,0x5c}.Any(k=>(GetAsyncKeyState(k)&0x8000)!=0))throw new IOException("检测到键盘修饰键正被按住，本次没有打开Skydive。松开后重新说唤醒词。");try{foreach(var k in keys)keybd_event(k,0,0,UIntPtr.Zero);}finally{foreach(var k in keys.Reverse())keybd_event(k,0,2,UIntPtr.Zero);}}
}
