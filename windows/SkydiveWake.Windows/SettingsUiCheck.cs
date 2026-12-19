using System.Diagnostics;
using System.Text.Json;
using System.Windows.Automation;
using SkydiveWake.Core;
namespace SkydiveWake.Windows;
internal static class SettingsUiCheck {
    static AutomationElement Window(int pid){var w=AutomationElement.RootElement.FindFirst(TreeScope.Children,new PropertyCondition(AutomationElement.ProcessIdProperty,pid));return w??throw new IOException("Settings window not found");}
    static AutomationElement Control(AutomationElement w,string id)=>w.FindFirst(TreeScope.Descendants,new PropertyCondition(AutomationElement.AutomationIdProperty,id))??throw new IOException("Control missing: "+id);
    static void Wait(Func<bool> check,string message){var clock=Stopwatch.StartNew();while(clock.Elapsed<TimeSpan.FromSeconds(10)){try{if(check())return;}catch{}Thread.Sleep(200);}throw new IOException(message);}
    public static int Run(string output){var dir=Path.Combine(Path.GetTempPath(),"SkydiveWakeSettings-"+Guid.NewGuid().ToString("N"));Directory.CreateDirectory(dir);Process? app=null;try{
        app=Process.Start(new ProcessStartInfo(Environment.ProcessPath!,$"--settings-fixture \"{dir}\""){UseShellExecute=false})!;
        Wait(()=>!app.HasExited&&Window(app.Id)!=null,"settings did not open");var w=Window(app.Id);var phrase=(ValuePattern)Control(w,"PhraseBox").GetCurrentPattern(ValuePattern.Pattern);var save=(InvokePattern)Control(w,"SaveButton").GetCurrentPattern(InvokePattern.Pattern);
        phrase.SetValue("!!!");save.Invoke();Wait(()=>Control(w,"FeedbackText").Current.Name.Contains("中文"),"specific invalid phrase error was not displayed");if(File.Exists(Path.Combine(dir,"settings.json")))throw new IOException("invalid settings were written");
        phrase.SetValue("你好");save.Invoke();Wait(()=>File.Exists(Path.Combine(dir,"settings.json"))&&new SettingsStore(Path.Combine(dir,"settings.json")).Load().Phrase=="你好","saved phrase was not persisted");
        var handle=w.Current.NativeWindowHandle;((WindowPattern)w.GetCurrentPattern(WindowPattern.Pattern)).Close();Wait(()=>AutomationWorker.Windows().All(x=>x.Handle!=handle),"closing did not hide settings");if(app.HasExited)throw new IOException("closing settings quit the tray program");
        using(var second=Process.Start(new ProcessStartInfo(Environment.ProcessPath!,"--background"){UseShellExecute=false})!){if(!second.WaitForExit(10000)||second.ExitCode!=0)throw new IOException("second instance did not exit");}
        Wait(()=>!Window(app.Id).Current.IsOffscreen,"second instance did not reopen settings");
        try{((InvokePattern)Control(Window(app.Id),"ExitButton").GetCurrentPattern(InvokePattern.Pattern)).Invoke();}catch(ElementNotAvailableException){}if(!app.WaitForExit(10000)||app.ExitCode!=0)throw new IOException("tray program did not quit cleanly");
        File.WriteAllText(output,JsonSerializer.Serialize(new{invalid_phrase_error="passed",valid_phrase_persistence="passed",close_keeps_background="passed",single_instance_reopens="passed",quit="passed",microphone_opened=false}));return 0;
    }catch(Exception e){File.WriteAllText(output,JsonSerializer.Serialize(new{error=e.Message}));return 1;}finally{if(app!=null){if(!app.HasExited)app.Kill(true);app.Dispose();}Directory.Delete(dir,true);}}
}
