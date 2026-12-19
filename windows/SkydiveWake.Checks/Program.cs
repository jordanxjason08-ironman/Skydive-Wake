using SkydiveWake.Core;
static void Check(bool ok,string reason){if(!ok)throw new Exception(reason);Console.WriteLine("PASS "+reason);}
Check(Policy.Hotwords("你好 skydive")=="SKYDIVE","independent uppercase hotword");
var m=new Matcher("你好 Skydive");Check(m.Observe("前面的话你好 SKYDIVE后面的话")==1,"phrase inside a sentence");Check(m.Observe("前面的话你好 SKYDIVE后面的话")==0,"incremental duplicate suppression");
m=new Matcher("你好 Skydive");m.Observe("你好 sky");m.End("你好 sky");Check(m.Observe("dive 继续")==1,"phrase spans recognizer segments");
Check(Policy.ShouldListen(SessionKind.Typing)&&Policy.Action(SessionKind.Typing)==WakeAction.EnterVoice,"typing to voice policy");
foreach(var s in new[]{SessionKind.Active,SessionKind.Unknown})Check(!Policy.ShouldListen(s)&&Policy.Action(s)==WakeAction.None,"preserve "+s);
foreach(var phrase in new[]{"", "!!!",new string('a',41)}){try{(new Settings{Phrase=phrase}).Validated();throw new Exception("validation accepted invalid phrase");}catch(ArgumentException e){Check(e.Message.Length>12,"specific field error");}}
var dir=Path.Combine(Path.GetTempPath(),"SkydiveWakeChecks-"+Guid.NewGuid());try{var path=Path.Combine(dir,"settings.json");var store=new SettingsStore(path);store.Save(new Settings{Phrase="你好"});Check(store.Load().Phrase=="你好","settings survive restart");try{store.Save(new Settings{Phrase="!!!"});}catch(ArgumentException){}Check(store.Load().Phrase=="你好","invalid save preserves previous config");File.WriteAllText(path,"not-json");try{store.Load();throw new Exception("corrupt configuration was accepted");}catch(System.Text.Json.JsonException){Check(File.ReadAllText(path)=="not-json","corrupt configuration preserved");}}finally{if(Directory.Exists(dir))Directory.Delete(dir,true);}
var a=Enumerable.Range(0,4800).Select(i=>(float)Math.Sin(i*.013)).ToArray();var whole=new MonoResampler(48000).Push(a);var chunked=new MonoResampler(48000);var all=new List<float>();foreach(var chunk in a.Chunk(137))all.AddRange(chunked.Push(chunk));Check(whole.SequenceEqual(all),"resampler callback boundary parity");
Check(!new Settings().IsBound,"unbound automation cannot run");
Console.WriteLine("All core checks passed.");
