$ErrorActionPreference='Stop'
Set-Location (Split-Path $PSScriptRoot -Parent)
function Check-Exit([string]$label) { if ($LASTEXITCODE -ne 0) { throw "$label failed ($LASTEXITCODE)" } }
New-Item -ItemType Directory -Force build/windows/native,build/windows/publish,dist/windows | Out-Null
$archives=@(
 @{Name='sherpa-onnx-v2.0.3-win-x64-shared-MT-Release-no-tts.tar.bz2';SHA='e1536db1fcd1dde829f3cf26dfdbf60909aee6984983f6cd16b03b1352ac43fc'},
 @{Name='sherpa-onnx-v2.0.3-win-x64-shared-MT-Release-no-tts-lib.tar.bz2';SHA='06bfa330d96cba1963fc7f43df1049db785e0662724a15ff8eb8467d3086db16'})
foreach($a in $archives){$file="build/windows/$($a.Name)";curl.exe -fL --retry 2 --connect-timeout 20 --max-time 180 "https://github.com/k2-fsa/sherpa-onnx/releases/download/v2.0.3/$($a.Name)" -o $file;Check-Exit 'native runtime download';if((Get-FileHash $file -Algorithm SHA256).Hash.ToLower() -ne $a.SHA){throw 'Native runtime digest mismatch'};tar -xf $file -C build/windows/native;Check-Exit 'native runtime extraction'}
$vswhere="${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe"
$vs=& $vswhere -latest -products '*' -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath
if(!$vs){throw 'Preinstalled MSVC not available'}
$vcvars=Join-Path $vs 'VC\Auxiliary\Build\vcvars64.bat'
$lib=Get-ChildItem build/windows/native -Recurse -Filter sherpa-onnx-c-api.lib | Select-Object -First 1
if(!$lib){throw 'sherpa import library missing'}
$cmd='call "'+$vcvars+'" && cl /nologo /LD /MT /O2 /D_CRT_SECURE_NO_WARNINGS /Dstrdup=_strdup /I Sources\CSpeech\include Sources\CSpeech\Speech.c /Fo:build\windows\Speech.obj /link /DEF:windows\native\Speech.def /OUT:build\windows\publish\SpeechBridge.dll "'+$lib.FullName+'"'
cmd /c $cmd;Check-Exit 'native bridge compilation'
Get-ChildItem build/windows/native -Recurse -Filter *.dll | ForEach-Object {Copy-Item $_.FullName build/windows/publish -Force}
# The MT build must not silently depend on a system-installed VC++ runtime.
foreach($dll in Get-ChildItem build/windows/publish -Filter *.dll){
 $command='call "'+$vcvars+'" >nul && dumpbin /dependents "'+$dll.FullName+'"'
 $dependencies=cmd /c $command;Check-Exit 'native DLL dependency inspection'
 $dependencies|Add-Content build/windows/native-dependencies.txt
 foreach($line in $dependencies){if($line -match '^\s+((?:MSVCP|VCRUNTIME|CONCRT)[A-Za-z0-9_]*\.dll)\s*$'){
  if(!(Test-Path (Join-Path 'build/windows/publish' $Matches[1]))){throw "Unbundled native CRT dependency: $($Matches[1])"}
 }}
}
$sdk=dotnet --list-sdks | Where-Object {$_ -match '^10\.'} | Select-Object -Last 1
if(!$sdk){throw 'Preinstalled .NET10 SDK unavailable; no unapproved tool installation'}
$version=($sdk -split ' ')[0]
@{sdk=@{version=$version;rollForward='disable'}}|ConvertTo-Json|Set-Content global.json
try {
 dotnet run --project windows/SkydiveWake.Checks -c Release;Check-Exit 'core checks'
 dotnet publish windows/SkydiveWake.Windows -c Release -o build/windows/publish -p:ContinuousIntegrationBuild=true;Check-Exit 'Windows publication'
} finally {Remove-Item global.json -ErrorAction SilentlyContinue}
if(!(Test-Path build/windows/input/Models)){throw 'Model input not supplied'}
Copy-Item build/windows/input/Models build/windows/publish -Recurse -Force
$manifest=Get-Content docs/architecture/dependencies.json -Raw|ConvertFrom-Json
foreach($row in $manifest.files|Where-Object {$_.group -in @('model','vad')}){$p=Join-Path 'build/windows/publish/Models' (Split-Path $row.file -Leaf);if((Get-FileHash $p -Algorithm SHA256).Hash.ToLower() -ne $row.sha256){throw "Model checksum mismatch: $($row.file)"}}
Copy-Item Resources/Licenses build/windows/publish -Recurse -Force
Copy-Item LICENSE build/windows/publish/Licenses/SkydiveWake-MIT.txt
# Preserve the license and third-party notices carried by both .NET runtime packs.
$cache=if($env:NUGET_PACKAGES){$env:NUGET_PACKAGES}else{Join-Path $env:USERPROFILE '.nuget/packages'}
$dotnetRoot=Split-Path (Get-Command dotnet).Source -Parent
foreach($component in @('Microsoft.NETCore.App.Runtime.win-x64','Microsoft.WindowsDesktop.App.Runtime.win-x64')){
 $count=0
 foreach($base in @((Join-Path $cache $component.ToLower()),(Join-Path $dotnetRoot "packs/$component"))){
  foreach($versionDir in Get-ChildItem $base -Directory -ErrorAction SilentlyContinue){
   foreach($notice in Get-ChildItem $versionDir.FullName -File | Where-Object {$_.Name -match '(?i)license|notice|third.party'}){
    Copy-Item $notice.FullName (Join-Path 'build/windows/publish/Licenses' ($component+'-'+$versionDir.Name+'-'+$notice.Name)) -Force
    $count++
   }
  }
 }
 if($count -eq 0){throw "Missing runtime license/notice files: $component"}
}

Copy-Item windows/INSTALL.txt build/windows/publish/INSTALL.txt
# NuGet MIT notices are supplied by the packages' official project license.
Copy-Item windows/NAudio-LICENSE.txt build/windows/publish/Licenses/NAudio-MIT.txt
$exe=(Resolve-Path build/windows/publish/SkydiveWake.exe).Path
function Run-App([string[]]$arguments,[string]$label,[int]$timeout=60){$p=Start-Process $exe -ArgumentList $arguments -PassThru;try{if(!$p.WaitForExit($timeout*1000)){throw "$label timed out"};if($p.ExitCode -ne 0){throw "$label failed ($($p.ExitCode))"}}finally{if(!$p.HasExited){$p.Kill($true)}}}
Run-App @('--replay',(Resolve-Path build/windows/input/hello.wav).Path,(Join-Path $PWD 'build/windows/asr.json')) 'bundled native ASR' 90
$result=Get-Content build/windows/asr.json -Raw|ConvertFrom-Json
if($result.wake_count -lt 1 -or $result.decoder_hotwords -ne 'SKYDIVE' -or $result.microphone_opened){throw 'Bundled native ASR did not match the synthetic mixed-language phrase'}
Run-App @('--automation-self-test',(Join-Path $PWD 'build/windows/automation.json')) 'fixture automation checks'
Run-App @('--settings-self-test',(Join-Path $PWD 'build/windows/settings-ui.json')) 'settings/background/single-instance checks' 90
Run-App @('--render-ui',(Join-Path $PWD 'build/windows/settings.png')) 'settings rendering'
$iscc=Get-Command ISCC.exe -ErrorAction SilentlyContinue
if(!$iscc){$p="${env:ProgramFiles(x86)}\Inno Setup 6\ISCC.exe";if(!(Test-Path $p)){throw 'Preinstalled Inno Setup missing'};$iscc=@{Source=$p}}
& $iscc.Source windows/installer.iss;Check-Exit 'installer build'
$setup=(Resolve-Path dist/windows/*Setup.exe).Path
$installPath=Join-Path $PWD 'build/windows/installed'
$p=Start-Process $setup -ArgumentList @('/VERYSILENT','/SUPPRESSMSGBOXES','/NORESTART',('/DIR="'+$installPath+'"')) -PassThru -Wait
if($p.ExitCode -ne 0){throw 'Installer smoke test failed'}
if(!(Test-Path "$installPath/SkydiveWake.exe") -or !(Test-Path "$installPath/Models/encoder.int8.onnx")){throw 'Installed app incomplete'}
if((Get-FileHash "$installPath/SkydiveWake.exe").Hash -ne (Get-FileHash $exe).Hash){throw 'Installed executable differs'}
$p=Start-Process "$installPath/SkydiveWake.exe" -ArgumentList @('--replay',(Resolve-Path build/windows/input/hello.wav).Path,(Join-Path $PWD 'build/windows/installed-asr.json')) -PassThru
if(!$p.WaitForExit(90000)){$p.Kill($true);throw 'Installed ASR replay timed out'}
if($p.ExitCode -ne 0 -or (Get-Content build/windows/installed-asr.json -Raw|ConvertFrom-Json).wake_count -lt 1){throw 'Installed ASR replay failed'}
$p=Start-Process "$installPath/unins000.exe" -ArgumentList @('/VERYSILENT','/SUPPRESSMSGBOXES','/NORESTART') -PassThru -Wait
if($p.ExitCode -ne 0){throw 'Uninstall check failed'}
$evidence=@{version='0.2.0-windows-test.1';native_asr=$result;automation=(Get-Content build/windows/automation.json -Raw|ConvertFrom-Json);settings_ui=(Get-Content build/windows/settings-ui.json -Raw|ConvertFrom-Json);installer_smoke='passed';installed_asr='passed';real_skydive_tested=$false;microphone_hardware_tested=$false;cpu_measured=$false;sdk=$version;runner=$env:ImageVersion}
$evidence|ConvertTo-Json -Depth 8|Set-Content dist/windows/Windows-validation.json
Copy-Item build/windows/settings.png dist/windows/Windows-settings.png
Get-ChildItem dist/windows -File|Where-Object {$_.Name -ne 'SHA256SUMS-Windows.txt'}|Sort-Object Name|ForEach-Object {"$((Get-FileHash $_.FullName -Algorithm SHA256).Hash.ToLower())  $($_.Name)"}|Set-Content -Encoding ascii dist/windows/SHA256SUMS-Windows.txt
Write-Host 'All automated build checks passed; actual Skydive, microphone hardware and CPU remain unverified.'
