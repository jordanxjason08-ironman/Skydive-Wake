#define AppVersion "0.2.0"
[Setup]
AppId={{C7388672-6A51-437B-9D29-6C4A26D92E37}
AppName=Skydive Wake
AppVersion={#AppVersion}
AppPublisher=Skydive Wake Community
AppPublisherURL=https://github.com/jordanxjason08-ironman/Skydive-Wake
DefaultDirName={localappdata}\Programs\Skydive Wake
DefaultGroupName=Skydive Wake
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0.19041
OutputDir=..\dist\windows
OutputBaseFilename=SkydiveWake-0.2.0-Windows-x64-TEST-Setup
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
UninstallDisplayIcon={app}\SkydiveWake.exe
AppMutex=Local\SkydiveWake.Instance
CloseApplications=yes
RestartApplications=no
LicenseFile=..\LICENSE
InfoBeforeFile=INSTALL.txt
[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"
Name: "chinesesimp"; MessagesFile: "compiler:Languages\ChineseSimplified.isl"
[Tasks]
Name: "desktopicon"; Description: "Create a desktop shortcut / 创建桌面快捷方式"; Flags: unchecked
[Files]
Source: "..\build\windows\publish\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs
[Icons]
Name: "{group}\Skydive Wake"; Filename: "{app}\SkydiveWake.exe"
Name: "{autodesktop}\Skydive Wake"; Filename: "{app}\SkydiveWake.exe"; Tasks: desktopicon
[Run]
Filename: "{app}\SkydiveWake.exe"; Description: "Open Skydive Wake / 打开 Skydive Wake"; Flags: nowait postinstall skipifsilent
[Registry]
Root: HKCU; Subkey: "Software\Microsoft\Windows\CurrentVersion\Run"; ValueName: "SkydiveWake"; Flags: uninsdeletevalue
