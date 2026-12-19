# Windows implementation

WPF settings + Windows Forms NotifyIcon, WASAPI input, bounded in-memory audio queue, one-thread sherpa-onnx2.0.3 using the same C bridge/models as macOS. No Python/cloud ASR, no recorded audio files. Settings live in `%LOCALAPPDATA%\SkydiveWake\settings.json`.

The user authorized dependency downloads on a GitHub Windows build runner and direct publication after checks. `windows/build.ps1` verifies official native archive digests, builds the existing C bridge, restores NAudio.Wasapi/Core2.2.1 and Microsoft .NET10 self-contained components, runs core checks/native synthetic recognition/fixture UI Automation, renders the WPF window, builds a per-user Inno Setup installer, installs/replays/uninstalls it. It uses preinstalled .NET10/MSVC/Inno Setup; it does not install tools on the developer's Mac. `workflow_dispatch` is manual only with a30-minute timeout; ordinary pushes do not trigger Windows runs.

`build-input.sha256` pins a staging archive of the same licensed model files already shipped in the Mac test release and an original system-synthesized test phrase. No personal recordings, experiments or internal history are included. The archive is a temporary draft-release input, not a user download, and is removed before public release.

The automation worker is a persistent child process: no process-per-poll overhead; the parent kills it on a2-second request timeout. Tree traversal is bounded. Automation needs explicit binding to a real window executable/title and actual typing/voice controls. No UI action is allowed when the state is unknown. The documented default launch shortcut is sent only when no bound window is found and no modifier key is held. Updates changing titles/controls require re-binding. We do not claim an undocumented universal Skydive Windows accessibility contract.

First-release limitation: actual Skydive linkage, physical microphone/device changes, sleep/lock and CPU/power have not been tested on a Windows user's PC. The CI fixture uses a separate test window, not Skydive. This is an unsigned public test build and may trigger SmartScreen; never turn off system protection to install it. Read INSTALL.txt.
