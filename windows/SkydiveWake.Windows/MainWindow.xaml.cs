using System.Diagnostics;
using System.Windows;
using Microsoft.Win32;
using SkydiveWake.Core;
using MessageBox=System.Windows.MessageBox;
namespace SkydiveWake.Windows;
public partial class MainWindow : Window {
    readonly Controller controller;readonly Action quit;
    ControlInfo[] typing=[];WindowInfo? bindingWindow;
    sealed record Device(string Id,string Name);
    internal MainWindow(Controller c,Action quit){InitializeComponent();controller=c;this.quit=quit;PhraseBox.Text=c.Settings.Phrase;ResumeBox.IsChecked=c.Settings.ResumeOnLaunch;LoginBox.IsChecked=IsLoginEnabled();LoadDevices();c.Changed+=()=>{if(IsVisible)Render();};IsVisibleChanged+=(_,_)=>{if(IsVisible)Render();};Closing+=(_,e)=>{if(!AllowClose){e.Cancel=true;Hide();}};Render();}
    internal bool AllowClose {get;set;}
    void Render(){StatusText.Text=controller.Status;DetailText.Text=controller.Detail;ToggleButton.Content=controller.Running?"暂停":"开始待命";TestButton.Content=controller.Testing?"结束测试":"测试唤醒（15秒）";TranscriptText.Text=controller.Testing?(controller.Transcript.Length>0?controller.Transcript:"等待你说话…")+(controller.TestHit?"\n唤醒词已命中":""):"";}
    void LoadDevices(){try{var items=AudioListener.Devices().Select(d=>new Device(d.Id,d.Name)).ToList();var id=controller.Settings.MicrophoneId;if(!items.Any(d=>d.Id==id))items.Add(new(id,"已断开的麦克风，请重新选择"));MicrophoneBox.ItemsSource=items;MicrophoneBox.SelectedItem=items.First(d=>d.Id==id);}catch{FeedbackText.Text="无法枚举麦克风，请连接输入设备并检查Windows麦克风权限。";}}
    void RefreshMicrophones(object s,RoutedEventArgs e)=>LoadDevices();
    async void SaveClick(object s,RoutedEventArgs e){try{await controller.Save(controller.Settings with{Phrase=PhraseBox.Text,MicrophoneId=(MicrophoneBox.SelectedItem as Device)?.Id??"",ResumeOnLaunch=ResumeBox.IsChecked==true});FeedbackText.Text="设置已保存。";}catch{FeedbackText.Text=controller.Detail;PhraseBox.Focus();}}
    async void TestClick(object s,RoutedEventArgs e){if(PhraseBox.Text.Trim()!=controller.Settings.Phrase){FeedbackText.Text="请先保存新的唤醒词，再开始试说。";return;}await controller.Test();}
    async void ToggleClick(object s,RoutedEventArgs e)=>await controller.Toggle();
    async void ReadWindows(object s,RoutedEventArgs e){var r=await controller.Automation.Ask(new("windows",controller.Settings));if(r.Error!=null){FeedbackText.Text=r.Error;return;}WindowBox.ItemsSource=r.Windows;WindowBox.SelectedItem=r.Windows?.FirstOrDefault(w=>w.Title.Contains("Skydive",StringComparison.OrdinalIgnoreCase));FeedbackText.Text="请选择实际的Skydive浮层窗口，不要选择ChatGPT主窗口。";}
    async void ReadTyping(object s,RoutedEventArgs e){if(WindowBox.SelectedItem is not WindowInfo w){FeedbackText.Text="请先读取并选择Skydive窗口。";return;}var r=await controller.Automation.Ask(new("controls",controller.Settings,w.Handle));if(r.Error!=null){FeedbackText.Text=r.Error;return;}bindingWindow=w;typing=r.Controls??[];VoiceBox.ItemsSource=typing.Where(c=>c.CanInvoke).ToArray();ActiveBox.ItemsSource=null;FeedbackText.Text="请选择打字模式中的开始语音/麦克风按钮。此步骤只读取，不会点击。";}
    static string Key(ControlInfo c)=>c.Name+"\n"+c.AutomationId;
    async void ReadActive(object s,RoutedEventArgs e){if(bindingWindow==null||VoiceBox.SelectedItem==null){FeedbackText.Text="请先读取打字模式按钮并选择开始语音按钮。";return;}var r=await controller.Automation.Ask(new("controls",controller.Settings,bindingWindow.Handle));if(r.Error!=null){FeedbackText.Text=r.Error;return;}var before=typing.Select(Key).ToHashSet();ActiveBox.ItemsSource=(r.Controls??[]).Where(c=>!before.Contains(Key(c))).ToArray();FeedbackText.Text="选择仅在语音会话时出现的控件。如果没有候选，请确认Skydive已经进入语音后重读。";}
    async void BindClick(object s,RoutedEventArgs e){if(bindingWindow==null||VoiceBox.SelectedItem is not ControlInfo v||ActiveBox.SelectedItem is not ControlInfo a){FeedbackText.Text="窗口、开始语音按钮和语音会话控件都需要选择。";return;}if(Key(v)==Key(a)||typing.Any(c=>Key(c)==Key(a))){FeedbackText.Text="语音会话控件不能在打字模式中已存在，请重新读取两种状态。";return;}try{await controller.Save(controller.Settings with{TargetTitle=bindingWindow.Title,TargetExecutable=bindingWindow.Executable,VoiceButton=new(v.Name,v.AutomationId),ActiveControl=new(a.Name,a.AutomationId)});FeedbackText.Text="Skydive绑定已保存，可试说唤醒词或开始待命。";}catch{FeedbackText.Text=controller.Detail;}}
    static bool IsLoginEnabled(){using var key=Registry.CurrentUser.OpenSubKey(@"Software\Microsoft\Windows\CurrentVersion\Run");return string.Equals(key?.GetValue("SkydiveWake") as string,$"\"{Environment.ProcessPath}\" --background",StringComparison.Ordinal);}
    void LoginClick(object s,RoutedEventArgs e){try{using var key=Registry.CurrentUser.CreateSubKey(@"Software\Microsoft\Windows\CurrentVersion\Run");if(LoginBox.IsChecked==true)key.SetValue("SkydiveWake",$"\"{Environment.ProcessPath}\" --background");else key.DeleteValue("SkydiveWake",false);LoginBox.IsChecked=IsLoginEnabled();FeedbackText.Text="登录启动设置已更新。下次是否待命由单独的自动待命选项决定。";}catch{LoginBox.IsChecked=IsLoginEnabled();FeedbackText.Text="无法修改当前用户的登录启动项，请检查系统策略或账户权限。";}}
    void PrivacyClick(object s,RoutedEventArgs e)=>Process.Start(new ProcessStartInfo("ms-settings:privacy-microphone"){UseShellExecute=true});
    void ExitClick(object s,RoutedEventArgs e)=>quit();
}
