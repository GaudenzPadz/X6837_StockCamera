# X6837 Stock Camera KernelSU Module

An experimental compatibility project for the Infinix HOT 40 Pro (X6837) stock camera app on PixelOS and other AOSP based ROMs. The repository is being prepared for its first commit. Earlier device experiments are pre-repository development history, not prior GitHub releases.

## Current baseline

The one maintained module source folder is `X6837_StockCamera_KSU/`. Update that folder in future commits; do not create versioned copies of the module source tree.

The folder currently describes module version 1.0.5 (versionCode 6). It includes a test-signed APK built from the stock camera app, a compatibility shim for the missing Transsion Hub class, and a layout adjustment for the X6837 display:

- Move the top toolbar upward by 50 dp, leaving room to check against the status bar and centered front-camera cutout.
- Scale the top toolbar, mode picker, and bottom controls by 15%.
- Add dark backgrounds behind the mode and shutter controls.
- Keep the preview layout at its original 4:3 ratio and do not change the camera stream size.

The user confirmed that an earlier test build opened and ran on PixelOS. The v1.0.5 layout has **not** yet been confirmed on-device. UI/CPU lag remains unresolved; the layout change is not a performance fix. See [PROGRESS.MD](PROGRESS.MD) for the pre-repository development record and current verification state.

## Repository layout

```text
.
├── README.md
├── PROGRESS.MD
├── REQUIREMENTS.md
└── X6837_StockCamera_KSU/
    ├── customize.sh
    ├── module.prop
    └── system_ext/app/TranssionCamera/
        ├── TranssionCamera.apk   # local proprietary payload; ignored by Git
        └── lib/arm64/            # local native libraries; ignored by Git
```

The APK and native libraries may exist in the local working folder for testing, but `.gitignore` excludes them. The GitHub source checkout therefore does not contain the proprietary payload and cannot produce an installable ZIP by itself. The root-level module folder is the sole maintained source tree. Build a test or full release package from its contents when needed; keep generated ZIPs out of the repository unless a future release workflow explicitly calls for them.

## Compatibility and testing

The first app launch crashed because `com.transsion.hubsdk.os.TranBuild`, normally supplied by Transsion Hub, was unavailable on PixelOS. A small compatibility shim makes the bundled Hub SDK select its AOSP verify-key fallback. It does not provide other Transsion services and does not guarantee compatibility with every ROM, camera HAL, mode, effect, or video path.

The camera app is installed under `/system_ext/app/TranssionCamera/`. Do not add permission XML, framework/vendor files, or persistent properties without evidence that the target ROM needs them. An app opening does not prove that every feature works.

Install only on a device with a recovery path and backup. After installing with KernelSU and rebooting, check startup, top-control clearance from the punch-hole, preview framing, mode switching, photo capture, video/audio, and stability. Measure lag separately from visual layout. If it fails, capture relevant logs and diagnose the actual missing component.

```powershell
adb logcat -b all | findstr /i "camera transsion fatal exception"
```

## Project boundaries and security

This is an independent compatibility and research project. It does not claim ownership of, affiliation with, or endorsement by Transsion, Infinix, XOS, PixelOS, or KernelSU. The project does not intend to steal, misrepresent, or improperly redistribute XOS/Transsion applications. Third-party copyrights, trademarks, and other rights remain with their respective owners. This statement is not a license, does not grant redistribution rights, and cannot guarantee that a claim will not be made. Do not publish a modified APK, proprietary libraries, firmware, or a module ZIP containing them unless you have confirmed the required rights and upstream license terms.

Contributions should focus on project-authored documentation, installer scripts, and reproducible patches. Avoid speculative permissions, framework/vendor files, or device properties. Issue reports should include device, ROM/Android version, module version, steps, and verification evidence. Redact personal information from logs. Label untested behavior clearly and avoid unsupported performance or compatibility claims.

This is an experimental Android systemless module. Keep a recovery path and avoid packages from unknown sources. Report suspected security issues privately to the maintainer, with personal data redacted. No dedicated security contact is configured. Never share the private APK signing key.
# X6837_StockCamera
An experimental compatibility project for the Infinix HOT 40 Pro (X6837) stock camera app
