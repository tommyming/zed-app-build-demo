# zed-xcode-mockup

A minimal SwiftUI iOS project plus Zed tasks and shell scripts that run a full Xcode loop from your editor:

- Build
- Run on a booted iOS Simulator
- Test
- Clean DerivedData

## Repo Layout

- `ZedXcodeDemo/` - iOS app + tests (`.xcodeproj`)
- `scripts/zed/` - automation scripts used by Zed tasks
- `.zed/tasks.json` - preconfigured task definitions

## Prerequisites

- macOS
- Xcode + Command Line Tools
- Zed (optional, for running tasks from the UI)

Verify toolchain:

```bash
xcodebuild -version
xcrun simctl help >/dev/null
```

## Quick Start

1. Open `ZedXcodeDemo/ZedXcodeDemo.xcodeproj` once in Xcode and let it finish initial setup.
2. Launch Simulator and boot an iPhone device.
3. From repo root, run scripts directly or use Zed tasks.

## Run via Zed Tasks

Tasks are defined in `.zed/tasks.json`:

1. `Xcode: Build (Debug)`
2. `Xcode: Run (Booted Simulator)`
3. `Xcode: Test (Booted Simulator)`
4. `Xcode: Clean DerivedData`

## Run via CLI

From repo root:

```bash
./scripts/zed/build.sh \
  --project ./ZedXcodeDemo/ZedXcodeDemo.xcodeproj \
  --scheme ZedXcodeDemo \
  --configuration Debug \
  --derived-data ./.build/DerivedData
```

```bash
./scripts/zed/run-ios.sh \
  --project ./ZedXcodeDemo/ZedXcodeDemo.xcodeproj \
  --scheme ZedXcodeDemo \
  --bundle-id com.example.ZedXcodeDemo \
  --configuration Debug \
  --derived-data ./.build/DerivedData
```

```bash
./scripts/zed/test.sh \
  --project ./ZedXcodeDemo/ZedXcodeDemo.xcodeproj \
  --scheme ZedXcodeDemo \
  --derived-data ./.build/DerivedData
```

```bash
./scripts/zed/clean.sh --derived-data ./.build/DerivedData
```

## Notes

- Scripts expect a booted iPhone simulator for `run-ios.sh` and `test.sh`.
- If multiple iPhone simulators are booted, the scripts use the first one and print a warning.
- Build artifacts are kept under `./.build/DerivedData`.

## Troubleshooting

- `No available iPhone simulators found`
  - Install an iOS runtime in Xcode (`Settings -> Components`).
- `No booted iPhone simulator found`
  - Boot an iPhone simulator in the Simulator app and retry.
- `Scheme '...' not found`
  - Check schemes with:

```bash
xcodebuild -list -project ./ZedXcodeDemo/ZedXcodeDemo.xcodeproj
```

