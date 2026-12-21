![Repo size](https://img.shields.io/github/repo-size/eco-by-different/WinPlay)
![Last commit](https://img.shields.io/github/last-commit/eco-by-different/WinPlay)

# WinPlay

WinPlay is a tiny and minimalist media player built exclusively for Windows.

It uses the native Windows multimedia components, so no FFmpeg, external codecs, libraries, or installation are required.

## Screenshot

![WinPlay 1.3](WinPlay.png)

## Antivirus Notice (False Positives)

The `.exe` binary is generated, which some sensitive antivirus engines, including Windows Defender or machine-learning based scanners, may flag as a false positive.

The underlying PowerShell script is clean. If your system blocks the `.exe`, you can safely run the raw `WinPlay.ps1` script instead.

## Features

- Video and audio playback
- Drag and drop (window or executable icon)
- Play, pause, stop and repeat
- Intuitive mouse controls (single-click to play/pause, double-click for fullscreen, scroll wheel for volume)
- Smooth seek bar with live time preview
- Independent volume control and mute
- Fullscreen mode with auto-hiding cursor and translucent OSD volume/mute indicator
- Windows Taskbar thumbnail Play/Pause button
- Keyboard shortcuts
- Hardware-accelerated playback when supported by Windows
- Automatic sleep prevention during playback
- Compact dark interface
- Single portable executable

## Controls & Keyboard shortcuts

### Mouse
- `Single-click` (video area) – Play / Pause
- `Double-click` (video area) – Toggle fullscreen
- `Scroll wheel` – Adjust volume (±5%)

### Keyboard
- `Space` – Play / Pause
- `Left` / `Right` – Seek ±5 seconds
- `Up` / `Down` – Adjust volume (±5%)
- `R` – Repeat
- `M` – Mute
- `F11` – Fullscreen
- `Esc` – Exit fullscreen
- `Ctrl+O` – Open media

## Requirements

- Windows Media Player Legacy runtime is required. On Windows 10/11 N, install the Media Feature Pack.
- Windows PowerShell 5.1 for the script version
- Playback support depends on the codecs and multimedia components available in Windows

## Usage

Open a media file using the **OPEN** button, via Windows **Open with**, or simply drag and drop it into the WinPlay window or icon.

## Changelog

### Version 1.3

A usability, fullscreen UX & bugfix update:

- Mouse Controls: Added instant single-click on the video surface to toggle Play/Pause (with zero delay) and mouse wheel scrolling anywhere in the window to adjust volume in 5% steps. Fullscreen toggling (via double-click or F11) is restricted to video files.
- Fullscreen UX & OSD: Mouse cursor now automatically hides after 2.5 seconds of inactivity in fullscreen mode and reappears on movement. Added a translucent top-right OSD overlay showing volume and mute changes.
- Smooth Seeking: Dragging the timeline slider now updates the time preview smoothly without stuttering, seeking once the mouse button is released.
- Improved Mute Logic: Switched to native IsMuted state so muting preserves the current volume slider position instead of dropping it to 0%.
- Bug Fixes & Resource Safety: Fixed the Windows Taskbar thumbnail button click handler ($handled.Value) and added explicit DestroyIcon cleanup to prevent native GDI handle leaks.

### Version 1.2

A small feature, polish & stability update:

- Playback loop: Added a Repeat button and R shortcut to automatically replay media.
- UI polish: Unified all control buttons to 76px width and added subtle color highlights for active Repeat (green) and Mute (red) states.
- Stability fixes: Improved file name handling on load, more accurate volume memory when unmuting, and cleaner resource cleanup on exit.

### Version 1.1

- Taskbar Thumbnail Toolbar: Added Windows taskbar integration (TaskbarList) featuring a dynamic Play/Pause button directly in the window preview, complete with custom vector-drawn icons and live state tooltips.
- Dedicated Mute Control: Added a MUTE button to the main control bar with visual feedback (red MUTE when muted) and dynamic volume percentage tooltips.
- Autoplay on Load: Media files now start playing immediately upon being opened or dragged into the player.
- Dynamic Window Title: The window title bar now automatically updates to display the currently loaded file name (e.g., filename.mp4 - WinPlay).
- Supports media files passed as command-line arguments, enabling playback through the Windows Open with menu.
- Single-File Enforcement: Restricted file selection (Multiselect = $false) and drag-and-drop operations strictly to a single media file at a time, displaying clear status messages (DROP ONE FILE AT A TIME., FOLDERS CANNOT BE OPENED...) for invalid drops.
- Centralized Path Validation: Added directory and file-existence checks inside Open-Media to prevent playback errors on invalid paths.
- Status Bar Styling: Standardized status messages to uppercase for cleaner visual consistency (PLAYING., PAUSED., STOPPED.).
- Code Readability: Added structured inline comments throughout the script to document Win32/COM interop, UI bindings, and event handlers.
- Duration Formatting: Refined time-formatting logic for videos exceeding one hour.

## Philosophy

WinPlay does not bundle its own playback engine. It provides a minimal interface for the multimedia capabilities already available in Windows.

Small application. Native Windows playback.

## License

MIT License

Copyright (c) 2026 Jan Simak

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
