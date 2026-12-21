# Requirements and external tools

The sole module source folder is `X6837_StockCamera_KSU/`. The Git repository contains its metadata and installer checks, but ignores the proprietary camera APK and native libraries. A Git clone alone cannot create an installable module ZIP.

## Device installation

- Infinix HOT 40 Pro (X6837) running a compatible Android ROM.
- Root access with KernelSU installed and working.
- A recovery/rollback method and a backup before testing.
- A locally prepared module ZIP whose APK and libraries match the file layout and checks in `X6837_StockCamera_KSU/customize.sh`.

The module is experimental. Compatibility with other devices, ROMs, camera HALs, camera modes, and effects is not established.

## Reproducing or changing the local payload

Obtain firmware and proprietary app files only from sources and under terms that allow your intended use. The working directory may contain local firmware, APKs, libraries, build outputs, and a signing key, but those are excluded from Git. Keep the private signing key private. The patched test APK must use the same signing key to update an already installed copy.

Tools used during the pre-repository extraction and APK work:

- **lpunpack.py** — extracts Android dynamic partitions from `super.img`. Upstream: [unix3dgforce/lpunpack](https://github.com/unix3dgforce/lpunpack). Requires Python 3.7 or newer.
- **fsck.erofs** — inspects and extracts EROFS images. Upstream: [erofs/erofs-utils](https://github.com/erofs/erofs-utils).
- **Android SDK Build Tools** — `zipalign` and `apksigner` for APK alignment and signing. Obtain from [Android Studio / SDK Manager](https://developer.android.com/tools) or official Android command-line tools.
- **Java Development Kit** — required by Android SDK tools.
- **Android Debug Bridge** — optional for device logs and testing. Obtain [Android SDK Platform-Tools](https://developer.android.com/tools/releases/platform-tools).
- **KernelSU** — device-side module installer and manager: [KernelSU](https://github.com/tiann/KernelSU).

Android platform dynamic-partition tools from AOSP were also used during development. They are not needed to install the prepared module and are not vendored here. Obtain them from the official [Android platform source](https://android.googlesource.com/platform/system/extras/).

## Distribution note

The module uses a proprietary Transsion/Infinix APK and bundled native libraries. The repository ignores these files. Before distributing a modified APK, libraries, firmware, or module ZIP containing third-party assets, verify that you have the necessary rights and follow applicable upstream licenses. A disclaimer does not grant those rights.
