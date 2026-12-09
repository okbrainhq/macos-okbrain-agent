# OkBrain macOS Agent

A menu bar app that prevents your Mac from going to sleep due to inactivity while it runs. The display can still sleep. No special macOS permissions are required.

Click the brain icon in the menu bar to toggle **Prevent Idle Sleep**. It is on by default, and the app remembers your choice. Turning it off or quitting the app restores normal idle sleep behavior.

## Build and run

Requires macOS 14 or later and the Xcode Command Line Tools.

```bash
./scripts/run.sh          # dev: dist/OkBrainMacOSAgent-Dev.app
./scripts/run.sh --prod   # prod: dist/OkBrainMacOSAgent.app
```

Use `./scripts/build.sh` with the same flags to build without launching. The dev and prod builds keep their separate bundle IDs and preferences. Quit a running copy before launching a rebuilt bundle. To replace an installed production agent, quit it first, then replace its app bundle with the new production build.

## Test

```bash
./scripts/test.sh
```

This checks the macOS power assertion lifecycle and validates both app bundles.
