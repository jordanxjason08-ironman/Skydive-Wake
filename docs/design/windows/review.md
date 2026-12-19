# Windows settings review

Scope: preserve the approved B direction in native WPF; review the actual Windows CI-rendered settings image and the implementation's interaction evidence. This is not a review of real Skydive, physical audio devices or power usage.

The actual render from run50465244936 has the existing pale background, deep green primary action, readable system Chinese text and single-column form. The status precedes configuration, labels are visible, feedback stays inline, and the connection workflow scrolls rather than clipping. A fixed maximum viewport is not assumed: the window has minimum dimensions and a ScrollViewer. Buttons keep native focus/disabled behavior; the main action has a clear label. No constant waveform, marketing decoration or animation was added. The icon derives from the existing authored wave mark, with provenance recorded next to the ICO.

State verification is separate: core checks cover phrase validation/persistence/matching and policy; native replay checks the packaged model/runtime/VAD; fixture UI Automation checks typing/active/unknown; additional main-window UI checks exercise save errors/persistence, close-to-tray, single-instance reopening and quit. Installer/replay/uninstall is checked independently. Consult the final Windows validation record for actual pass/fail status.

Disposition: the inspected render preserves the approved direction. Public distribution must remain explicitly experimental until real Skydive binding, microphone hardware, sleep/device behavior and Windows CPU are verified. No user trial is required for publication under the user's instruction, and no claim of those unperformed tests is made.
