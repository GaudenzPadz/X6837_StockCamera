# Progress

Updated: 2026-12-21

## First repository baseline

The initial Git commit will contain the project documentation and the one canonical module folder, `X6837_StockCamera_KSU/`. Work before that commit is recorded below as pre-repository development history. There are no prior Git commits or published project releases.

The canonical folder currently has `module.prop` version 1.0.5 / versionCode 6. The APK and native libraries are present locally but excluded from Git by `.gitignore`; only project-authored module metadata and installer checks are intended for the first commit. A fresh clone will need separately and lawfully obtained payload files before packaging an installable module.

## Pre-repository development history

- Extracted the X6837 dynamic partitions from `super.img` with `lpunpack.py`; extracted `/app/TranssionCamera` from `system_ext_a.img` using `fsck.erofs`.
- Prepared the camera APK and its 42 ARM64 native libraries locally. Stock `oat` files were omitted. No unverified privileged-permission XML was added.
- Added KernelSU installer checks for a non-empty APK and all 42 non-empty ARM64 libraries.
- The initial app crash identified missing `com.transsion.hubsdk.os.TranBuild`, normally supplied by Transsion Hub. Added a minimal compatibility shim so the bundled SDK selects its AOSP verify-key fallback. Test APK builds use a local StockCAM signing key.
- v1.0.2 resolved the startup crash and was confirmed to open and remain running on the user's phone.
- v1.0.3 introduced a preview-layout adjustment. The user confirmed the app still worked, but the controls and screen layout remained too compact.
- v1.0.4 increased preview fill and scaled the controls. It was an intermediate experiment, not a confirmed release.
- v1.0.5 is the current local baseline. It shifts the top toolbar upward by 50 dp, scales the top/mode/bottom control layers by 15%, places black backgrounds behind the mode and shutter areas, and retains the original 4:3 preview layout without changing stream dimensions.

## v1.0.5 verification and open work

- User device configuration: 1080 × 2460, 420 dpi, 411 dp smallest width, rotation 0. The centered front camera cutout needs on-device clearance checking.
- DEX assembly completed at 6,036,368 bytes. The APK's embedded DEX checksum matched the assembled DEX.
- APK alignment and v3 signature verification passed. Its certificate SHA-256 matches the earlier test APK signer: `f731b74e10e619e4fa214841454b76f0e32e2ba096e7e98e0d108ee19da890ea`.
- The v1.0.5 test ZIP passed `zip -T`, had `customize.sh` and `module.prop` at the archive root, and contained 42 ARM64 libraries. It was a local generated artifact, not a public release.
- v1.0.5 has not been confirmed on-device. ADB was not connected during this workspace pass, so punch-hole spacing, mode transitions, framing, and regressions remain unverified.
- UI lag remains unresolved. Earlier measurements showed about 81% janky frames, a 40 ms median and 69 ms 90th percentile, and roughly 1 ms GPU time. These measurements suggested UI/CPU work, but no performance change has been verified.

## Git and next steps

- Git is initialized on branch `main`; no initial commit or remote is configured.
- The source tree should remain one module folder, `X6837_StockCamera_KSU/`, updated in place with future commits. Historical experiment names above are notes, not directories to recreate.
- Before a future full release, test v1.0.5 on the X6837 for punch-hole clearance, top spacing, 4:3 framing, lower dark panel, camera modes, capture, and stability. Compare lag separately.
- Confirm distribution rights before publishing any package containing proprietary camera assets. The legal/project boundaries are in README; tool and device prerequisites are in REQUIREMENTS.
