# X6837 Stock Camera KernelSU Module

An experimental compatibility project for the Infinix HOT 40 Pro (X6837) stock camera app on PixelOS and other AOSP based ROMs. The repository is public; previous device experiments are pre-release development history, not separate maintained source folders.

## Current baseline

The one maintained module folder is `X6837_StockCamera_KSU/`. Future module changes update this folder in place. The connected X6837 is currently running test module v1.0.8 (versionCode 9); live UI inspection confirms the adjusted toolbar bounds. See [PROGRESS.MD](PROGRESS.MD) for the current diagnostic results and remaining checks.

The v1.0.8 UI adjustment reapplies the adaptive top offset after Transsion's top-bar updater refreshes its child controls. Control sizing adapts to logical display width, and toolbar travel adapts to display height with a 90 dp cap. The preview ratio and camera stream remain unchanged. Generated test packages and device captures are kept locally and excluded from Git.

This is a responsive layout adjustment, not a wider optical field of view or camera zoom change. On-device checks confirm the toolbar adjustment is applied. Beauty mode was reported smooth after the camera had been open for a while; cold/warm testing is still needed before optimizing. An intermittent video-freeze report remains unconfirmed, so no speculative APK or stream changes were made. See [PROGRESS.MD](PROGRESS.MD) for findings and next checks. A different-device reference module was inspected locally for research only; none of its payload or installer was copied into this project.

## Repository layout

```text
.
├── README.md
├── PROGRESS.MD
├── REQUIREMENTS.md
├── scripts/
│   └── dev-ksu.ps1
└── X6837_StockCamera_KSU/
    ├── customize.sh
    ├── module.prop
    └── system_ext/app/TranssionCamera/
        ├── TranssionCamera.apk   # local proprietary payload; ignored by Git
        └── lib/arm64/            # local native libraries; ignored by Git
```

The APK and native libraries can exist locally for device testing, but `.gitignore` excludes them. A GitHub checkout does not contain proprietary payload and cannot create an installable ZIP by itself. Keep the module source in this single folder; build release packages from its contents only when needed.

## Local KernelSU development helper

With USB debugging already enabled and the phone connected, run `./scripts/dev-ksu.ps1` from the repository root in PowerShell to validate the ZIP's module ID, install it with root `ksud`, reboot, verify the installed version, launch the camera, and save a UI dump and logcat under the ignored `Stock_Rom_Files/_tools/diagnostics/dev-loop/` directory. Use `-NoReboot` to install without rebooting. Recovery options are `./scripts/dev-ksu.ps1 -DisableModule` and `./scripts/dev-ksu.ps1 -UninstallModule`. The helper does not change persistent USB/ADB settings.

## Compatibility and testing

The initial crash was caused by missing `com.transsion.hubsdk.os.TranBuild`, normally supplied by Transsion Hub. A small compatibility shim makes the bundled Hub SDK select its AOSP verify-key fallback. It does not provide other Transsion services and does not guarantee compatibility with every ROM, camera HAL, mode, effect, or video path.

The camera app is installed under `/system_ext/app/TranssionCamera/`. Do not add permission XML, framework/vendor files, or persistent properties without evidence that the target ROM needs them. An app opening does not prove that every feature works.

Install only on a device with a recovery path and backup. After installing with KernelSU and rebooting, check top-icon margins, toolbar clearance from the status bar and centered punch-hole, preview framing, mode switching, photo capture, video/audio, and stability. Compare UI lag separately from layout. If it fails, capture relevant logs and diagnose the actual missing component.

```powershell
adb logcat -b all | findstr /i "camera transsion fatal exception"
```

## Project boundaries and security

This is an independent compatibility and research project. It does not claim ownership of, affiliation with, or endorsement by Transsion, Infinix, XOS, PixelOS, or KernelSU. The project does not intend to steal, misrepresent, or improperly redistribute XOS/Transsion applications. Third-party copyrights, trademarks, and other rights remain with their respective owners. This statement is not a license, does not grant redistribution rights, and cannot guarantee that a claim will not be made. Do not publish a modified APK, proprietary libraries, firmware, or a module ZIP containing them unless you have confirmed the required rights and upstream license terms.

Contributions should focus on project-authored documentation, installer scripts, and reproducible patches. Avoid speculative permissions, framework/vendor files, or device properties. Issue reports should include device, ROM/Android version, module version, steps, and verification evidence. Redact personal information from logs. Label untested behavior clearly and avoid unsupported performance or compatibility claims.

This is an experimental Android systemless module. Keep a recovery path and avoid packages from unknown sources. Report suspected security issues privately to the maintainer, with personal data redacted. No dedicated security contact is configured. Never share the private APK signing key.
