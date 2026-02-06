# CamCue 🎥🧠

A lightweight macOS teleprompter that lives in your notch (or floats anywhere), designed for meetings and video recording.

Built with SwiftUI + AppKit (macOS 14.7+).

---

## ✨ Features

### 🧠 Notch Mode

- Unobtrusive prompter UI appears under the notch
- Smooth scrolling (display-link driven)
- Speed + font controls

### 🪟 Floating Mode

- Optional resizable always-on-top floating prompter window
- Same UI + controls as notch mode

### ⌨️ Global Hotkeys (Accessibility Required)

Works even when another app is focused.

- **`Space`**
  - If hidden → Start prompter with last chosen mode + start scrolling
  - If visible → Play / Pause
- **`Esc`**
  - If visible → Hide prompter(s)
  - If hidden → No-op
- **`R`** → Reset scroll to the top
- **`↑ / ↓`** → Adjust scroll speed
- **`← / →`** → Adjust font size

### ✅ Follow Mode

- Optional guide line for reading
- Script scrolls relative to the guide

### 🎚 **Live Controls**

- Scroll speed
- Font size
- Follow mode (guide line)
  
### 🖱 **Scroll & Scrub**

- Mouse / trackpad scroll
- Smooth real-time scrubbing even while playing

### ⚡ **DisplayLink-based scrolling**

- Smooth, frame-synced movement
- Natural speed scaling (no dead zones)

### 🔒 **Discreet Mode**

- Prevents screen sharing / recording when enabled

---

## 🖥 Requirements

- macOS **14.7+**
- Xcode **15+** (Recommended)
- Accessibility Permission (Required for Global Hotkeys)

---

## 🚀 Getting Started

1. Clone the repo:

    ```bash
    git clone https://github.com/NehangPatel23/CamCue.git
    cd CamCue
    ```

2. Open the project:

    ```bash
    open CamCue.xcodeproj
    ```

3. Build & run from Xcode.

4. When prompted, grant Accessibility permissions:

- System Settings → Privacy & Security → Accessibility

- Enable CamCue

---

## 🧩 Architecture Overview

- SwiftUI for UI

- AppKit for window + notch panel management

- DisplayLink (AppKit) for smooth scrolling

- Event Tap for global keyboard shortcuts
  
<br>

**Key Components:**

- `PrompterEngine` – Scrolling logic & timing

- `WindowManager` – Notch / floating window control

- `EventTapHotkeyManager` – Global keyboard handling

- `NotchPrompterView` – Main UI

- `PrompterViewport` – clipped, scrollable text container

---

## 🛠 Roadmap

- [ ] Persist settings & last mode

- [ ] Voice Mode (auto play/pause while speaking)

- [ ] Script editor window

- [ ] Multiple script support

- [ ] App icon polish & distribution build

---

## 🙌 Credits

Built by Nehang Patel <br>
Inspired by the minimalist teleprompter tool, [Moody](https://moody.mjarosz.com/).
