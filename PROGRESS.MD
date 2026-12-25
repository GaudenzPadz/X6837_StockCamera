# Progress

Updated: 2026-12-25

## Current module baseline

The public repository maintains one module folder: `X6837_StockCamera_KSU/`. The active on-device test module is v1.0.8 / versionCode 9 on the connected Infinix HOT 40 Pro running Android 13 (`Infinix/X6837-OPPJ`, build `260113V567`). The proprietary APK is not editable from this repository; do not make speculative binary or camera-stream changes without a reproducible fault and a rollback plan.

## Device findings

- The user confirmed v1.0.7 is active. `adb shell pm path com.transsion.camera` returns `/system_ext/app/TranssionCamera/TranssionCamera.apk`.
- A direct hash comparison later showed the local APK and device APK matched before preparing v1.0.8.
- A live UI dump captured while the camera was foreground showed `top_bar_layout_root` at `[0,0][1080,401]`; visible top control children occupied y=280–401. Mode picker begins at y=1839 and bottom bar at y=2006. The device display is 1080 × 2460 at 420 dpi.
- v1.0.7's calculated toolbar offset was about 60dp, but the row remained visibly low. Inspection found Transsion's `TopBarUpdateHelper` refreshes child translations during top-bar updates. The earlier one-time offset was therefore applied at the wrong stage and did not persist.
- Direct `adb install -r` is rejected because Android marks the camera package as a persistent app (`INSTALL_FAILED_INVALID_APK: Package com.transsion.camera is a persistent app`). Install/update through the KernelSU module overlay instead.

## v1.0.8 change

- Reapply the responsive toolbar translation after `TopBarUpdateHelper.update()` finishes its animations and control refresh. This targets the stage that previously reset the position.
- Preserve display-responsive control scaling and the 4:3 preview layout; do not alter camera stream dimensions.
- APK was aligned and APK v3 signature verification passed with the established StockCAM test key. The installer checks exact APK bytes and all 42 non-empty ARM64 libraries.
- Local test ZIP: `Stock_Rom_Files/_tools/releases/test/X6837_StockCamera_KSU_AOSP_Test_v1.0.8.zip`. ZIP integrity passed. Generated packages remain outside Git.
- v1.0.8 was installed through `/data/adb/ksu/bin/ksud module install` on the connected phone; KernelSU completed payload checks and reported successful installation. After reboot, the active module metadata reports version 1.0.8.
- Before v1.0.8, visible toolbar items were y=280–401. After v1.0.8, the live UI dump reports `top_bar_container` at `[0,0][1080,232]` and visible setting controls at y=111–232. This is a measured 169px upward move. The full preview surface remains `[0,0][1080,2460]`, and the mode/bottom layout is unchanged.
- `scripts/dev-ksu.ps1` provides ZIP validation, root `ksud` install, reboot/wait, version verification, camera launch, UI dump/log capture, and disable/uninstall recovery actions. It leaves USB/ADB settings unchanged. Its captures are stored under the ignored `Stock_Rom_Files/_tools/diagnostics/dev-loop/` directory.

## Beauty performance investigation (2026-12-25)

- The toolbar positioning is now active and confirmed at `[111,232]`; the prior reason for deferring this issue no longer applies.
- Switched to BEAUTY and verified it was selected. A short `dumpsys gfxinfo` window showed 107 frames, 68 janky (63.55%), 31 ms median, 65 ms p90, 85 ms p95 and 150 ms p99. A second shorter window showed 26 frames, 17 janky (65.38%), 32 ms median and 77 ms p90. These samples include mode-transition/UI activity and are too brief/noisy to attribute the lag specifically to Beauty processing.
- There is no stable PHOTO comparison yet: the attempted gfxinfo reset/collection returned zero frames after the camera had fallen into its power-saving screen. Do not claim a Beauty-vs-PHOTO performance delta from these measurements.
- No reproducible Java crash, native fatal signal, or ANR attributable to the camera was found in the fresh Beauty test log. The user later reported Beauty is working with no noticeable lag after leaving the camera open for a while. This may indicate warm-up/cache effects, but needs cold-versus-warm repeat testing before concluding. Do not apply a performance patch or lower preview/capture resolution based on the earlier short/noisy samples.

### Reference-module research summary

- The locally inspected reference is an XOS 16 / Infinix Note EDGE (X6887) module, while this target is the X6837 on Android 13. Its app and native-library payload is a different generation; overlapping library names had different sizes or hashes. Do not copy that payload.
- Its installer targets an older Magisk flow, not this KernelSU module. Its properties are not demonstrated performance fixes for this camera.
- Its Beauty assets and native dependencies do not establish the cause of X6837 lag. Keep performance work based on matched device traces. The reference archive and detailed notes remain local under ignored `Stock_Rom_Files/_tools/`.

## Preview, video, and toolbar checks (2026-12-25)

- Current UI dump confirms `top_bar_container` at `[0,0][1080,232]` and setting controls at y=111–232. Mode picker and shutter bounds remain in their expected locations. This verifies the v1.0.8 layout change is applied on the active camera screen; the user still needs to judge the status-bar/punch-hole clearance in person.
- PHOTO with the square capture size selected continues to use a 1080×1080 preview stream; this does not establish that every capture mode uses the same framing/crop.
- In VIDEO, the UI selection was verified and `dumpsys media.camera` showed a 1920×1080 `SurfaceTexture` preview plus 1920×1080 video-encoder output. The earlier square-photo observations must not be generalized to VIDEO. No stream-size change was made.
- A controlled recording reached 00:00:53 and camera dumps showed 3,053 frames delivered to the encoder. It was stopped through the camera shutter and returned to the idle VIDEO UI. No camera-attributed fatal exception/ANR was reproduced during this check. This does not rule out the user's intermittent freeze; the resulting clip has not been played back or checked for audio, duration, or dropped-frame defects.
- Camera/HAL dumps include buffer-error messages associated with the recording stream around stop/teardown. Their exact relation to the report is unproven; retain full timestamped diagnostics and inspect a reproduced freeze before changing the video pipeline.
- Earlier broad `gfxinfo` figures and the new short Beauty windows are not representative benchmarks; there is not yet a matched PHOTO-vs-BEAUTY frame-timeline/CPU trace.

## Next debugging steps

1. User visually confirms top-control clearance and whether Beauty mode lag is still noticeable.
2. For any lag comparison, keep the same lens, scene, display conditions, and interaction; collect matched PHOTO/BEAUTY Perfetto frame timeline/CPU traces and mode-specific logs.
3. For the intermittent video freeze, record a timestamped short clip with audio, check the actual saved clip, and capture logcat plus camera/codec state before, during, and immediately after the freeze. Include selected resolution/FPS and whether another mode switch preceded it.
4. Only patch the module after a trace ties a fault to project-authored behavior. The current repository has no camera-app source, so an APK/HAL processing fix cannot be responsibly inferred from layout or UI-jank data alone.

## Latest diagnostic pass (2026-12-25)

- Read the local reference notes and diagnostic captures under `Stock_Rom_Files/_tools/diagnostics/`. The reference module is a different XOS16/X6887 generation; no payload or generic property is safe to transplant. It notes Beauty later felt smooth, supporting cold-versus-warm checks before performance tuning.
- The Beauty UI capture shows Beauty selected and the preview active without a modal/loading overlay. This is consistent with the user's later smooth-beauty report but is not a controlled frame-time benchmark.
- The prior 53-second recording showed 3,053 encoder frames. Its output still has not been played back to validate continuity/audio. Teardown buffer errors are present but not tied to the reported freeze.
- A new 20-second video attempt in this session did not create a new MP4, so it is not counted as a valid recording test. Video freeze is not fixed or ruled out.
- A later rolling gfxinfo sample showed 33.16% janky frames, 18 ms median, and 53 ms p90. It is not comparable to older samples because interaction and collection windows differed; no matched cold/warm Beauty-versus-PHOTO baseline exists.
- Reconfirmed mode-specific active streams: square PHOTO uses a 1080×1080 preview with 2944×2944 JPEG capture; VIDEO uses a 1920×1080 preview and encoder output. Do not generalize square PHOTO geometry to video.
