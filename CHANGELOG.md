# Changelog

## 1.4.5

- **Odyssey 3D · Film/TV** preset: screen plane 0.45 (was 0.55) — less ghosting — and 3D strength 2.96 (was 2.83).

## 1.4.4

- **New preset: Odyssey 3D · Film/TV** — for movies and shows: Half SBS, Depth Anything V2 Large, depth resolution
  644, 3D strength 2.83, screen plane 0.55, foreground boost 0.3, edge fix 2, MLBW L2 + inpaint, both eyes, screen
  edges flat, depth anti-aliasing, no flip TTA.
- **Odyssey 3D · Max quality** updated: depth resolution 644 (was 518), flip TTA off; 3D strength 2.2, screen plane
  0.45, foreground boost 0, edge fix 1, MLBW L2 + inpaint, both eyes, screen edges flat, depth anti-aliasing.
- Depth resolution **644** is labelled *(slower - higher quality)*.
- The date is gone from the bottom left; the version stays.
- **Moments timeline:** moments are dark green boxes at their true length with small outward arrows on both ends; a
  short moment on a long film gets its arrow handles just outside it, so it's still easy to grab, move and resize.
  Resizing keeps the other end exactly where it was (no sliding), down to a quarter of a second. Double-click a
  moment to type its length in seconds.
- **Moments slide only by their handle:** a numbered handle under each moment slides it; dragging inside a moment
  does nothing, so resizing can't accidentally move it.
- **Select and delete moments:** click a moment (or its handle) to select it — it gets a bright outline — and press
  **Delete** next to Clear (or the Delete key) to remove it. Right-click no longer deletes — it opens a pop-up to type
  the moment's length in seconds (so does double-click). New moments start selected.
- **Undo / Redo** (↶ ↷ next to + Add moment, or Ctrl+Z / Ctrl+Y) for every change to your moments: add, slide,
  resize, type a length, remove, clear.
- **Zoom the moments timeline** (− / + / Reset): zooms around the white line down to a 2-second view for picking
  exact frames; the filmstrip reloads with the exact frames of the zoomed range and the ruler shows hundredths of a
  second. The mouse wheel scrolls a zoomed timeline, Ctrl + wheel zooms, and the view follows the white line.
- **The Preview slider lines up with the timeline:** its knob is placed with the timeline's own geometry, so it is
  always exactly above the white line, also when zoomed in. Arrow keys step one frame (Shift: 1 s, Page Up/Down:
  10 s), the wheel steps frames, and the time (shown under PREVIEW) has hundredths.
- **Middle-mouse drag** scrolls the moments timeline left and right.
- **Snap moments to the playhead:** the white line is moved only with the Preview slider (clicking the timeline no
  longer moves it). Drag a moment's arrow near the line and that end snaps exactly to it — the line turns green while
  snapped — so you can set a start, slide on, and set an end. Moving a moment snaps its start or end too. The Preview
  slider is 100× finer than before (about 0.06 s per step on a 107-minute film).
- **Preview frame** renders exactly the frame at the timeline playhead (the Preview slider is 10× finer, too). Its
  window now follows the Live view rules: it opens compact at the picture's shape, can be made much smaller, has a
  size grip and a view menu, and stays open — Preview frame again shows the new frame in the same window.
- **2D scrub view:** selecting a video shows it in 2D under the queue at the playhead; scrubbing the timeline or the
  Preview slider shows the nearest keyframe instantly, then the exact frame when you pause.

## 1.4.3

- **Auto-convert dropped videos** (checkbox next to **+ Files**, off by default): videos dragged into the queue start converting right
  away with the current settings. If a conversion is already running, they join the end of it. Only the dropped
  videos are converted — other items waiting in the queue are left alone.
- **Your last-used settings are always kept.** They're saved every few seconds when something changes and on close
  (so a Windows shutdown or a crash doesn't lose them), written safely with a backup copy, and restored at start —
  including **Auto-convert dropped videos**, the **preset you last chose** (shown again in the menu) and the settings
  tab that was open. They live in `%APPDATA%\Stereo3DStudio`, outside the install folder, so Update, Fresh install and
  the setup wizard's Uninstall never touch them.
- Choosing a preset no longer switches app options back to their defaults (Auto-convert, Keep awake, Live view,
  Open when done, the Lotus image preset switch, sub-folders, settings in file names).

## 1.4.2

- **SHARP: steady fine detail (video).** New option under SHARP render, on by default: the previous frame is lined up
  with optical flow (OpenCV DIS) and the fine detail is steadied wherever it matches, which reduces SHARP's frame-to-
  frame shimmer (about a third less flicker in tests). Moving objects, occlusions and scene cuts are left alone, and
  the thresholds calibrate themselves on each shot. Setup now installs `opencv-python-headless`.
- **SHARP: predict and render at the same time.** On NVIDIA GPUs, SHARP predicts the next frame on its own CUDA stream
  while the current frame is rendered — same output, less waiting. If the GPU runs out of memory it falls back to one
  frame at a time by itself.
- **Keep the PC awake while converting** (GPU tab, on by default): Windows won't go to sleep during a conversion; the
  screen can still turn off.
- Ideas from jerg-git's ComfyUI-SHARP-VR-Video v0.2–v0.4 (temporal detail stabilization, pipelined inference and
  rendering, display-awake protection) — implemented independently for Stereo3D Studio.
- **Setup wizard: Update or Fresh install.** Setup finds an existing install and offers **Update** (replaces the
  program files only; models, settings, Python and PyTorch stay — quick, and a missing or broken runtime is rebuilt
  automatically) or **Fresh install** (sets up Python and PyTorch again, and offers to move models over from older
  Stereo3D Studio folders next to the new one — it asks first, never replaces files and deletes nothing). The default
  folder is now `C:\Apps\Stereo3DStudio`.
- **Fix: "closed with an error (code 103) … No Python at …".** The installer could build the app's runtime on top of
  a Python 3.12 that belonged to another app on the PC; when that app was moved, updated or removed, Stereo3D Studio
  couldn't start. Setup now always downloads and uses its own Python inside the install folder (`runtime_python`),
  ignores Pythons and uv settings found elsewhere, and checks the result.
- If the runtime ever goes missing, the error now says to run the setup again to repair it (models are kept).

## 1.4.1

- **SHARP is several seconds faster per frame.** Apple's SHARP code sent all ~1.2 million splats to the CPU every frame
  to take their shapes apart (a float64 SVD), and the renderer then put the same shapes back together. Stereo3D Studio
  now keeps the splat shapes on the GPU and skips that step entirely — identical results. (Thanks to jerg-git's
  ComfyUI-SHARP-VR-Video v0.2.0 for pointing at this step.)
- **SHARP render now defaults to Fast — 720p** (also in the Experimental · SHARP preset): about twice as fast as
  1080p, at a usable speed. Balanced — 1080p is still there for a little extra sharpness.
- The method is now listed as **SHARP 3D scene (experimental · Apple · jerg-git)**, crediting jerg-git's
  ComfyUI-SHARP-VR-Video.
- The SHARP preset is renamed **Experimental · SHARP 3D scene image (Odyssey)**.
- cuDNN picks the fastest kernels for SHARP's fixed 1536×1536 input.

## 1.4
- **SHARP 3D scene (experimental)** — a new stereo method using Apple's SHARP: each picture becomes a 3D scene of
  Gaussian splats, filmed by two virtual cameras, so edges and revealed areas come from real geometry instead of
  shifted pixels. Works on images, folders and videos (frame by frame, with sound; the depth range is smoothed
  between frames), with 3D strength, Screen plane, all layouts except VR180, the 16:9 side bars, two-file saving,
  Preview frame and Conversion / Moments preview.
- SHARP splat renderer works in strips of the image with tight per-splat footprints: memory stays small and fixed
  (a full frame used to overflow the graphics card, which made video crawl) and it's more accurate. Each eye is
  rendered straight at its final size (half width for Half SBS), and **SHARP render** (720p / 1080p / full) caps the
  render size for video. New preset **Experimental · SHARP 3D scene (Odyssey)**.
- Stereo3D Studio renders SHARP's splats with its own PyTorch renderer, so nothing has to be compiled.
- SHARP's weights (2.7 GB, Apple research-use-only license) download in the Models window.
- **Standard Windows setup wizard** (Stereo3DStudio_v1.4_Setup.exe): per-user install without admin rights, live
  setup log, Start-menu entry and uninstall from Windows Settings → Apps. Updating into the same folder always keeps
  your downloaded models; the uninstaller asks before deleting them.

## 1.2
- **Lotus depth** (lotus-depth-d-v2-0-disparity, the model behind kijai's ComfyUI-Lotus): very fine, crisp depth
  for photos and stills, and it works well for video too (slower). Downloads automatically on first use
  (about 3.8 GB, Apache-2.0).
- New preset **Images · Lotus (sharp detail)**: Lotus at depth resolution 1036, flip TTA, edge fix 1,
  MLBW L2 + inpaint, Half SBS.
- Adding images switches to that preset automatically; adding videos afterwards switches back to your previous
  settings. Turn it off in Settings → Files.
- **Lotus-2 (experimental, images only):** the FLUX.1-dev-based successor to Lotus, for the most detailed depth.
  One-time guided setup in Models → “Set up Lotus-2 (experimental)…”: needs a Hugging Face token with the
  FLUX.1-dev license accepted; downloads ~34 GB, converts the model to 4-bit so it fits 16 GB GPUs, then keeps
  about 7 GB. Minutes per image.
- Lotus download shows its progress (queue status and log) the first time it's used.
- New output layout **Depth map only** — just the greyscale depth map, for images and videos (`name_DEPTH`).
- New **Save images as** option (Settings → Files): one 3D image, two images (left + right eye, `name_L` /
  `name_R`), or two images (colour + depth map, `name_RGB` / `name_DEPTH`).
- Fixed: images that aren't 16:9 (4:3, 3:2, portrait) now get side bars in each eye like videos, so side-by-side 3D
  lines up on the Odyssey 3D.
- Cleaner load screen: no light gradient around the edges.

## 1.1
- **Apple Depth Pro 2** depth models: Small, Base, Large and Huge+. Sharp edges and temporally stable depth
  for video — each frame also looks at the 16 frames before it, so the depth doesn't flicker. Download them in
  the Models window (Apple ML Research Model License: research use only, non-commercial).
- The Models window shows each model's own license.
- **Moments preview** for A/B testing: place your own moments on a new filmstrip timeline (under the Reel)
  and convert just those. The moments stay fixed and are shared by every clip in the queue, so you can rerun
  them with another model or settings and compare like for like; each run is kept (`_01`, `_02`…).
  Thanks to [u/pagineinternet](https://www.reddit.com/user/pagineinternet/) on Reddit for the idea!
- The load screen no longer shows "Loading GPU engine…".

## 1.0.3
- Fixed "Invalid argument returned 22" on some phone and stock videos (full-range `yuvj420p`, 4:2:2, 4:4:4):
  these now decode on the CPU, because the engine's GPU-decode path only supports standard 4:2:0 video.

## 1.0.2
- **4:3 videos now convert correctly** (DVDs, classic cartoons and TV). Each eye gets black side bars so the
  side-by-side / top-bottom frame is 16:9: 3D displays split the screen in half, and a 4:3 frame that the player
  shrank to fit put each eye in the wrong place. Video tab: "Fit 4:3 videos to 16:9" (on by default).
- Non-square-pixel videos (DVD 720×480 / 720×576) are converted to square pixels first, so the picture keeps its
  real shape instead of looking stretched.

## 1.0.1
- New **Processing size** setting (Video tab), default 1080p: 4K videos are scaled down before converting,
  which is several times faster and stays inside GPU memory. Choose 1440p, 4K or Source size for more detail.
- Videos larger than 1080p automatically use a smaller batch so they don't overflow GPU memory.

## 1.0 — first public release
- Windows GPU installer: private Python, PyTorch CUDA build matched to your driver, default depth model.
- Queue with thumbnails, drag & drop, per-row remove, "open folder when done".
- Odyssey 3D presets: Half SBS, Depth Anything V2 Large, MLBW + inpaint, flip TTA.
- Conversion preview reel: random moments spread through a movie, converted with your settings.
- Live view, pinned to the main window or floating.
- Titles: fade in / hold / fade out at the start or end, with font, placement, opacity and 3D depth.
- Frame preview with side-by-side, anaglyph, wiggle and single-eye views.
- Model manager for non-commercial depth models; models folder next to the app.
- Settings stored inside output videos; model name in file names; never overwrites earlier outputs.
- Licensed under the PolyForm Noncommercial License 1.0.0: free for noncommercial use, not for sale.
- NVENC / NVDEC, automatic GPU out-of-memory recovery, live speed graph, render time and ETA.
