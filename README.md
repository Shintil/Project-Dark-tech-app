# Project-Dark-tech-app# Greep – BLE finger controller (Flutter, Android)
 
An Android app that connects over Bluetooth Low Energy to an **HM-10** module (CC2541, sold as "HM-20") wired to a **Raspberry Pi Pico**. The Pico drives 3 servos that pull and push fingers. The app has one button per finger and an orange **Stop alles** button.
 
---
 
## 1. What to download / install
 
| What | Why | Where |
|---|---|---|
| **Git for Windows** | Flutter needs it | git-scm.com (default options) |
| **Android Studio** | Provides the Android SDK, emulator and USB drivers | developer.android.com/studio |
| **Flutter SDK** | The framework (install to `C:\src\flutter`, not `Program Files`) | docs.flutter.dev/get-started/install |
| **VS Code** | The editor | code.visualstudio.com |
| **Flutter extension** (VS Code) | Run/debug/hot reload; also installs the Dart extension | VS Code → Extensions (`Ctrl+Shift+X`) |
| **nRF Connect** (phone app, optional) | Test the HM-10 on its own before using the app | Play Store |
 
In Android Studio → **More Actions → SDK Manager → SDK Tools**, tick and apply:
 
- Android SDK Command-line Tools (latest)
- Android SDK Platform-Tools
- Android Emulator
 
> The emulator has **no Bluetooth**. Test the BLE parts on a real phone.
 
---
 
## 2. Install Flutter (Windows)
 
```powershell
mkdir C:\src
cd C:\src
git clone https://github.com/flutter/flutter.git -b stable
```
 
Add Flutter to PATH (PowerShell), then **close and reopen VS Code and all terminals**:
 
```powershell
[Environment]::SetEnvironmentVariable("Path", [Environment]::GetEnvironmentVariable("Path", "User") + ";C:\src\flutter\bin", "User")
```
 
Verify:
 
```powershell
flutter --version
flutter doctor --android-licenses
flutter doctor
```
 
You need green checks for **Flutter**, **Android toolchain** and **VS Code**. The red marks for *Visual Studio* (Windows desktop apps) and *Chrome* (web) can be ignored.
 
Common fixes:
 
- *cmdline-tools component is missing* → install Command-line Tools in the SDK Manager.
- *Android SDK not found* → `flutter config --android-sdk "C:\Users\<you>\AppData\Local\Android\Sdk"`
- *'flutter' is not recognized* → PATH not set, or the terminal was not restarted.
 
---
 
## 3. Create / set up the project
 
```powershell
flutter create ble_controller
cd ble_controller
flutter pub add flutter_blue_plus permission_handler material_ui
flutter pub get
```
 
If you still have `import 'package:flutter/material.dart';` anywhere, migrate it:
 
```powershell
dart fix --apply --code=migrate_design_widgets
flutter pub get
```
 
### Android permissions
 
In `android/app/src/main/AndroidManifest.xml`, inside `<manifest>` and above `<application>`:
 
```xml
<uses-permission android:name="android.permission.BLUETOOTH_SCAN" android:usesPermissionFlags="neverForLocation" />
<uses-permission android:name="android.permission.BLUETOOTH_CONNECT" />
<uses-permission android:name="android.permission.BLUETOOTH" android:maxSdkVersion="30" />
<uses-permission android:name="android.permission.BLUETOOTH_ADMIN" android:maxSdkVersion="30" />
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" android:maxSdkVersion="30" />
```
 
If the build complains about `minSdkVersion`, set `minSdk = 21` (or higher) in `android/app/build.gradle(.kts)`.
 
---
 
## 4. Project files (`lib/`)
 
| File | Purpose |
|---|---|
| `main.dart` | App, control screen, status card, command tiles |
| `app_theme.dart` | `AppColors` and `buildTheme()` (the Greep design) |
| `commands.dart` | Finger tiles: icon, label, servo number; `releaseCommand` |
| `device_link.dart` | `DeviceLink` interface (+ `FakeLink` for testing without hardware) |
| `hm10_link.dart` | Real BLE connection to the HM-10 (`FFE0` / `FFE1`) |
| `scan_page.dart` | Scan list; tapping a device returns it to the control screen |
 
Note: `flutter_blue_plus` needs a `license:` argument on `connect()`. `License.free` is for personal, non-profit and educational use. Commercial use needs a paid license.
 
---
 
## 5. Run the app
 
Phone setup: **Settings → About phone → tap Build number 7×**, then **Developer options → USB debugging**. Plug in the phone and accept the prompt.
 
```powershell
flutter devices          # your phone should be listed
flutter run              # debug build with hot reload (or press F5 in VS Code)
```
 
In the app: tap **Verbind** → allow Bluetooth permissions → tap the HM-10 (usually named `HMSoft`) → use the finger tiles.
 
The HM-10 LED blinks while unconnected and stays solid when connected. It only accepts **one** connection at a time, so close nRF Connect first.
 
### Keep it on the phone (works without the PC)
 
```powershell
flutter run --release            # installs a fast release build on the phone
flutter build apk --release      # or build an APK file
```
 
The APK ends up in `build\app\outputs\flutter-apk\app-release.apk`. If installing over the debug version fails with a signature conflict, uninstall the app from the phone first.
 
### Useful commands
 
```powershell
flutter pub get                  # fetch packages after changing pubspec.yaml
flutter clean                    # fix strange build errors, then pub get again
flutter doctor -v                # detailed setup report
flutter install                  # install the last build on the connected phone
```
 
In a running debug session: `r` = hot reload, `R` = hot restart, `q` = quit.
 
---
 
## 6. How the buttons map to commands
 
The app writes plain text to the HM-10's characteristic **`FFE1`** (service **`FFE0`**), terminated with a newline.
 
| App button | Sent to the Pico |
|---|---|
| Wijsvinger (servo 1) | `trek 1` / `duw 1` (alternates on each tap) |
| Middelvinger (servo 2) | `trek 2` / `duw 2` |
| Ring + pink (servo 3) | `trek 3` / `duw 3` |
| Stop alles (orange) | `stop` (no number = all servos) |
 
- `trek` = pull, `duw` = push, `stop` = stop immediately.
- Each `trek`/`duw` runs for `DUUR_MS` (2 s) on the Pico and then stops by itself.
- The app only remembers the last command it sent. It does not know the finger's real position.
- Servo numbering (1 = pointer, 2 = middle, 3 = ring + pinkie) is set in `commands.dart`.
 
---
 
## 7. Hardware (Pico, MicroPython)
 
```
HM-10    VCC -> VBUS | GND -> GND | TXD -> GP1 (Pico RX) | RXD -> GP0 (Pico TX)
Servo 1  signal -> GP2
Servo 2  signal -> GP3
Servo 3  signal -> GP4
All servos: red -> 5V, brown/black -> GND (same GND as the Pico)
```
 
UART runs at 9600 baud. Settings in the Pico script: `STIL` (neutral value per servo; try 88/92 if a servo creeps), `SNELHEID` (speed), `OMGEKEERD` (reverse pull/push per servo), `DUUR_MS` (move duration).
 
If the Pico resets or the servos jitter, power the servos from a separate 5V supply and connect its GND to the Pico's GND.
 
---
 
## 8. Troubleshooting
 
| Problem | Try |
|---|---|
| `flutter` not recognized | Check PATH (`C:\src\flutter\bin`), restart VS Code/terminal |
| Gradle/build errors | `flutter clean`, `flutter pub get`, run again (needs internet) |
| `license` parameter error | Remove `license: License.free,` in `hm10_link.dart` |
| Scan list is empty | Allow permissions, make sure nRF Connect isn't connected to the HM-10, use a real phone |
| "FFE0/FFE1 not found" | Check the UUIDs in nRF Connect; clone modules can differ |
| Connected but nothing moves | Send `stop 1` then `trek 1` in nRF Connect; check the Pico's serial output (`Commando: ...`) |
| Servo turns the wrong way | Set that servo's entry in `OMGEKEERD` to `True` on the Pico |
| Servo creeps when stopped | Adjust its `STIL` value (88 or 92) on the Pico |
 
---
 
## 9. Ideas for later
 
- Scan a QR code and send its text as a command (`mobile_scanner` package).
- Listen to the Pico's replies (`Servo 1: klaar`) via notifications on `FFE1` to show real finger state.
- Custom app icon and splash screen.
 
