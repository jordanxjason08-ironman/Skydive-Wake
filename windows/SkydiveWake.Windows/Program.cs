using System.Diagnostics;
using System.Text.Json;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Media;
using System.Windows.Media.Imaging;
using System.Windows.Automation;
using Microsoft.Win32;
using SkydiveWake.Core;
using Forms=System.Windows.Forms;
using Application=System.Windows.Application;
using Button=System.Windows.Controls.Button;
using Window=System.Windows.Window;
using MessageBox=System.Windows.MessageBox;
namespace SkydiveWake.Windows;
internal static class Program {
    [STAThread]static int Main(string[] args){
        if(args.Contains("--automation-worker")){Console.InputEncoding=new System.Text.UTF8Encoding(false);Console.OutputEncoding=new System.Text.UTF8Encoding(false);return AutomationWorker.Run();}
        if(args.Contains("--replay")){try{File.WriteAllText(args[2],Speech.Replay(args[1],"你好 skydive"));return 0;}catch(Exception e){File.WriteAllText(args[2],JsonSerializer.Serialize(new{error=e.GetType().Name}));return 1;}}
        if(args.Contains("--settings-self-test"))return SettingsUiCheck.Run(args[1]);
        if(args.Contains("--fixture"))return Fixture();
        if(args.Contains("--automation-self-test"))return AutomationCheck(args[1]);
        using var singleton=new Mutex(true,@"Local\SkydiveWake.Instance",out bool first);using var show=new EventWaitHandle(false,EventResetMode.AutoReset,@"Local\SkydiveWake.Show");if(!first){show.Set();return 0;}
        var app=new Application{ShutdownMode=ShutdownMode.OnExplicitShutdown};
        var settingsPath=Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData),"SkydiveWake","settings.json");if(args.Length==2&&args[0]=="--settings-fixture"){var testPath=Path.GetFullPath(args[1]);if(!testPath.StartsWith(Path.Combine(Path.GetTempPath(),"SkydiveWakeSettings-"),StringComparison.OrdinalIgnoreCase))return 2;settingsPath=Path.Combine(testPath,"settings.json");}
        var store=new SettingsStore(settingsPath);Settings settings;
        bool corrupt=false;try{settings=store.Load();}catch{corrupt=true;settings=new();}
        // A corrupt file is never silently overwritten. Leave the original intact and ask the user to back it up.
        if(corrupt){MessageBox.Show("设置文件损坏或版本不兼容。原文件已保留，请先备份并重命名以下文件，再重新打开程序：\n"+settingsPath,"Skydive Wake");return 1;}
        var controller=new Controller(app.Dispatcher,store,settings);Forms.NotifyIcon? tray=null;MainWindow? window=null;bool exiting=false;
        async void Quit(){if(exiting)return;exiting=true;await controller.DisposeAsync();if(tray!=null){tray.Visible=false;tray.Dispose();}if(window!=null){window.AllowClose=true;window.Close();}app.Shutdown();}
        window=new MainWindow(controller,Quit);
        void Show(){window.Show();window.WindowState=WindowState.Normal;window.Activate();}
        tray=new Forms.NotifyIcon{Icon=System.Drawing.Icon.ExtractAssociatedIcon(Environment.ProcessPath!)??System.Drawing.SystemIcons.Application,Text="Skydive Wake - 已暂停",Visible=true};var menu=new Forms.ContextMenuStrip();menu.Items.Add("打开设置",null,(_,_)=>Show());menu.Items.Add("暂停 / 继续",null,async(_,_)=>await controller.Toggle());menu.Items.Add("退出",null,(_,_)=>Quit());tray.ContextMenuStrip=menu;tray.DoubleClick+=(_,_)=>Show();controller.Changed+=()=>tray.Text=("Skydive Wake - "+controller.Status)[..Math.Min(63,("Skydive Wake - "+controller.Status).Length)];
        var cts=new CancellationTokenSource();_=Task.Run(()=>{while(!cts.IsCancellationRequested){if(show.WaitOne(500))app.Dispatcher.BeginInvoke(new Action(Show));}});
        bool sleeping=false,locked=false;
        PowerModeChangedEventHandler power=(_,e)=>{if(e.Mode is PowerModes.Suspend or PowerModes.Resume)app.Dispatcher.BeginInvoke(new Action(async()=>{sleeping=e.Mode==PowerModes.Suspend;await controller.Suspend(sleeping||locked);}));};
        SessionSwitchEventHandler session=(_,e)=>{if(e.Reason is SessionSwitchReason.SessionLock or SessionSwitchReason.SessionUnlock)app.Dispatcher.BeginInvoke(new Action(async()=>{locked=e.Reason==SessionSwitchReason.SessionLock;await controller.Suspend(sleeping||locked);}));};
        SystemEvents.PowerModeChanged+=power;SystemEvents.SessionSwitch+=session;
        app.Exit+=(_,_)=>{cts.Cancel();SystemEvents.PowerModeChanged-=power;SystemEvents.SessionSwitch-=session;};
        app.Startup+=async(_,_)=>{if(!args.Contains("--background")||!settings.IsBound)Show();if(args.Contains("--render-ui")){Show();await Task.Delay(500);SaveScreenshot(window,args[1]);Quit();return;}if(settings.ResumeOnLaunch&&settings.IsBound)await controller.Toggle();};
        app.DispatcherUnhandledException+=(_,e)=>{e.Handled=true;MessageBox.Show("程序遇到未处理的问题，正在停止采集。请重新打开Skydive Wake；已保存的设置会保留。","Skydive Wake");Quit();};
        app.Run();return 0;
    }
    static void SaveScreenshot(Window w,string file){var bmp=new RenderTargetBitmap((int)w.ActualWidth,(int)w.ActualHeight,96,96,PixelFormats.Pbgra32);bmp.Render(w);using var f=File.Create(file);var encoder=new PngBitmapEncoder();encoder.Frames.Add(BitmapFrame.Create(bmp));encoder.Save(f);}
    static int Fixture(){var app=new Application();var panel=new StackPanel();var start=new Button{Content="Start fixture voice",Name="VoiceStart"};var stop=new Button{Content="End fixture voice",Name="VoiceStop",Visibility=Visibility.Collapsed};AutomationProperties.SetAutomationId(start,"FixtureStart");AutomationProperties.SetName(start,"Start fixture voice");AutomationProperties.SetAutomationId(stop,"FixtureStop");AutomationProperties.SetName(stop,"End fixture voice");start.Click+=(_,_)=>{panel.Children.Remove(start);panel.Children.Add(stop);stop.Visibility=Visibility.Visible;};stop.Click+=(_,_)=>{panel.Children.Remove(stop);panel.Children.Add(start);};panel.Children.Add(start);app.Run(new Window{Title="Skydive Wake Automation Fixture",Content=panel,Width=400,Height=250});return 0;}
    static int AutomationCheck(string output){using var fixture=Process.Start(new ProcessStartInfo(Environment.ProcessPath!,"--fixture"){UseShellExecute=false})!;using var client=new AutomationClient();try{
        WindowInfo? target=null;for(int i=0;i<20&&target==null;i++){Thread.Sleep(250);var reply=client.Ask(new("windows",new())).GetAwaiter().GetResult();target=reply.Windows?.FirstOrDefault(w=>w.Title=="Skydive Wake Automation Fixture");}if(target==null)throw new IOException("fixture window not discovered");
        var settings=new Settings{TargetTitle=target.Title,TargetExecutable=target.Executable,VoiceButton=new("Start fixture voice","FixtureStart"),ActiveControl=new("End fixture voice","FixtureStop")};
        var p=client.Ask(new("probe",settings)).GetAwaiter().GetResult();if(p.Probe?.State!=SessionKind.Typing)throw new IOException("fixture typing detection failed");
        client.Ask(new("voice",settings)).GetAwaiter().GetResult();Thread.Sleep(250);p=client.Ask(new("probe",settings)).GetAwaiter().GetResult();if(p.Probe?.State!=SessionKind.Active)throw new IOException("fixture voice invocation failed");
        p=client.Ask(new("voice",settings)).GetAwaiter().GetResult();if(p.Probe?.State!=SessionKind.Active)throw new IOException("fixture active protection failed");
        var root=AutomationElement.FromHandle(new IntPtr(target.Handle));var stop=root.FindFirst(TreeScope.Descendants,new PropertyCondition(AutomationElement.AutomationIdProperty,"FixtureStop"));((InvokePattern)stop.GetCurrentPattern(InvokePattern.Pattern)).Invoke();Thread.Sleep(250);
        var wp=(WindowPattern)root.GetCurrentPattern(WindowPattern.Pattern);wp.SetWindowVisualState(WindowVisualState.Minimized);Thread.Sleep(250);
        var hidden=client.Ask(new("probe",settings)).GetAwaiter().GetResult();if(hidden.Probe?.State!=SessionKind.Inactive)throw new IOException("hidden typing window must stay wakeable; observed "+hidden.Probe?.State+" / "+hidden.Error);
        wp.SetWindowVisualState(WindowVisualState.Normal);Thread.Sleep(250);
        var unknown=client.Ask(new("probe",settings with {VoiceButton=new("missing"),ActiveControl=new("missing")})).GetAwaiter().GetResult();if(unknown.Probe?.State!=SessionKind.Unknown)throw new IOException("unknown state protection failed");
        var missing=client.Ask(new("probe",settings with{TargetExecutable=Path.Combine(Path.GetTempPath(),"missing-skydive-"+Guid.NewGuid()+".exe")})).GetAwaiter().GetResult();if(missing.Probe?.State!=SessionKind.Unknown)throw new IOException("missing application protection failed");
        File.WriteAllText(output,JsonSerializer.Serialize(new{fixture_ui_automation="passed",missing_application_protection="passed",hidden_typing_wake_policy="passed",real_skydive_tested=false}));return 0;
    }catch(Exception e){File.WriteAllText(output,JsonSerializer.Serialize(new{error=e.Message}));return 1;}finally{if(!fixture.HasExited)fixture.Kill(true);}}
}
