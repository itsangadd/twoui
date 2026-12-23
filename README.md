# TwoUI

![Banner](https://raw.githubusercontent.com/itsangadd/twoui/refs/heads/main/Banner%401x.png)

**Lock Screen customization tweak for iOS 15 – 17.7.2 (with iOS 18.0 - 26.0.1 support in beta) inspired by AIM Pro and Waktos 2**

TwoUI replaces the stock iOS Lock Screen UI with a customizable lock screen UI.
---

## ✨ Features

* **Live Lock Screen Customizer:** Double tap the clock on your Lock Screen to open the customization sheet.
* **5 Clock Modes:**
  * **Stacked:** Classic hours over minutes.
  * **1-Line:** Compact side-by-side `HH:mm` layout.
  * **Analog:** Circular `12 / 3 / 6 / 9` analog clock.
  * **Glass:** Translucent tinted numerals.
  * **3D Shadow:** Crisp small shadows behind numbers.
* **10 Built-in Fonts:** Heavy, Condensed, Rounded, Serif, Mono, Didot, Futura, Bubbly, Brush, and UltraThin.
* **Independent Clock & Date Styling:** Customize colours (preset swatches, HSB sliders, or custom `#HEX` codes), fonts, sizes (up to `320pt`), vertical line spacing, and X/Y positions.
* **12-Hour / 24-Hour Support & One Tap Reset:** Toggle time formats, show/hide the date label, or reset all preferences cleanly.

---

## 📱 Compatibility

* **iOS Versions:** iOS 15.0 – iOS 17.7.2 (Personally tested on iPhone XR on iOS 16.4 with iOS 18.0 - iOS 26.0.1 in beta)
* **Jailbreaks:** Rootless (Dopamine, palera1n rootless).

---

## 📦 Installation

### Via Package Manager (Recommended)
1. Add the repository **`https://apt.itsangad.com`** to your package manager of choice.
2. Search for **TwoUI** and install.
3. Respring your device.

### Manual `.deb` Installation
1. Download the latest `.deb` from the [Releases](../../releases) tab.
2. Open it in **Filza** or open directly to your package manager of choice and install.
3. Respring your device.

---

## 🎨 How to Use and Configure

1. Wake your device to the Lock Screen.
2. **Double-tap directly on the TwoUI clock** to open the bottom customizer sheet.
3. Set up your desired lock screen layout.
4. Tap **Done** to save and close (or **Reset** to restore defaults and respring).

---

## 🛠️ Building from Source

Requires [Theos](https://theos.dev) with an iOS 16.5+ SDK.

```bash
git clone https://github.com/itsangadd/twoui.git/
cd twoui

# Compile for Rootless (iOS 15 - 26)
make clean && make package THEOS_PACKAGE_SCHEME=rootless
```

---

## 👤 Author

* **Angad Singh** — [https://itsangad.com](https://itsangad.com)
