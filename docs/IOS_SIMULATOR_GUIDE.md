# Running Lumen on the iPhone Simulator

Lumen is a native SwiftUI app. There is no web build, no Node, and no CocoaPods.

## Prerequisites

- macOS with **Xcode 16+** (includes the iOS 17 SDK and simulators)

## Open and run

```bash
open Lumen.xcodeproj
```

1. In the toolbar, select the **Lumen** scheme.
2. Pick an iPhone simulator destination (e.g. **iPhone 16 Pro**).
3. Press **Run** (⌘R).

The app launches into onboarding on first run, then into the main experience.

## Notes for the Simulator vs. a device

Some capabilities require real hardware and degrade gracefully in the Simulator:

| Feature              | Simulator                          | Device                          |
|----------------------|------------------------------------|---------------------------------|
| Tuner (mic)          | Uses the Mac mic if available      | Full autocorrelation pitch      |
| Haptics              | Silent (no Taptic Engine)          | Accent/tick/lock feedback       |
| AR fretboard overlay | Styled fallback backdrop + guides  | Live front camera + guides      |
| Now playing          | Featured fallback track            | Reads the system Music player   |

## Resetting onboarding

Settings → About → **Replay Onboarding**, or delete the app from the Simulator.

## Project layout

The project uses an Xcode **file-system synchronized group**, so any file added
under `Lumen/` is compiled automatically — no need to edit `project.pbxproj`.
