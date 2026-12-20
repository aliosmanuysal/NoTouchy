<p align="center">
  <img src="docs/banner.png" alt="NoTouchy — clean your mac without it freaking out." width="100%">
</p>

<p align="center">
  <a href="https://github.com/aliosmanuysal/NoTouchy/releases/latest"><img src="https://img.shields.io/github/v/release/aliosmanuysal/NoTouchy?style=for-the-badge&color=8e5cf6&label=release" alt="Latest release"></a>
  <a href="https://github.com/aliosmanuysal/NoTouchy/releases"><img src="https://img.shields.io/github/downloads/aliosmanuysal/NoTouchy/total?style=for-the-badge&color=ff4fd8" alt="Downloads"></a>
  <img src="https://img.shields.io/badge/macOS-14%2B-2fe0ff?style=for-the-badge&logo=apple&logoColor=white" alt="macOS 14+">
  <img src="https://img.shields.io/badge/Swift-SwiftUI-f05138?style=for-the-badge&logo=swift&logoColor=white" alt="Swift + SwiftUI">
  <a href="LICENSE"><img src="https://img.shields.io/github/license/aliosmanuysal/NoTouchy?style=for-the-badge&color=22c55e" alt="MIT license"></a>
</p>

<p align="center">
  <b><a href="https://github.com/aliosmanuysal/NoTouchy/releases/latest/download/NoTouchy.zip">⬇️ Download</a></b>
  &nbsp;·&nbsp;
  <b><a href="https://aliosmanuysal.github.io/NoTouchy/">🌐 Website</a></b>
  &nbsp;·&nbsp;
  <b><a href="https://github.com/aliosmanuysal/NoTouchy/issues/new">🐛 Report a bug</a></b>
  &nbsp;·&nbsp;
  <b><a href="#-türkçe">🇹🇷 Türkçe</a></b>
</p>

---

## 🫧 What is this?

You try to wipe your MacBook keyboard and suddenly the screen wakes up, Spotlight opens, the volume hits 100, `ffffffffffff` lands in your group chat and something gets force-quit.

**NoTouchy** fixes that. One click and your keyboard goes numb (the trackpad too, if you want), so you can scrub every key like nobody's watching. Free, tiny, open source. No account, no tracking, no subscription.

## ✨ Features

|   |   |
|---|---|
| ⌨️ **Keyboard mode** | Every key goes numb: letters, modifiers, F-keys, brightness, volume, media, Spotlight, Dictation, Globe/fn. The trackpad stays alive so you can unlock. |
| 🙅 **Everything mode** | Keyboard **and** trackpad locked, cursor frozen. Unlocks itself after 30 s, 1, 2 or 5 min. |
| 🔓 **Hold-to-unlock** | Press and hold the on-screen button for 1.5 s. A wipe across the trackpad won't do it by accident. |
| 🛟 **Emergency exit** | Hold **left ⌘ + right ⌘** for 3 seconds. Always works, in both modes. |
| 🔦 **Smudge finder** | The lock screen is near-black, so dust and fingerprints on the display pop. Flip it to white with one click. |
| 💥 **Keys-absorbed counter** | Every blocked press sends out a ripple and bumps the counter. Cleaning, but make it fun. |
| ⇪ **Caps Lock restored** | Caps Lock toggles in hardware even when blocked. NoTouchy puts it back the way it was. |
| 🌙 **No display sleep** | The screen stays on while you clean. |
| ⚡ **Instant start** | Global shortcut **⌃⌥⌘L**, plus a menu bar icon. |
| 🖥️ **Multi-display** | Covers every connected screen. |

## 📸 Screenshots

<table>
  <tr>
    <td width="36%" valign="top"><img src="docs/main-window.png" alt="Main window"><p align="center"><sub>pick a mode, hit start</sub></p></td>
    <td valign="top">
      <img src="docs/lock-keyboard.png" alt="Keyboard mode lock screen"><p align="center"><sub>keyboard mode: hold the button to unlock</sub></p>
      <img src="docs/lock-everything.png" alt="Everything mode lock screen"><p align="center"><sub>everything mode: sit back, it unlocks itself</sub></p>
    </td>
  </tr>
</table>

## ⬇️ Install

### Download (easiest)

1. Grab **[NoTouchy.zip](https://github.com/aliosmanuysal/NoTouchy/releases/latest/download/NoTouchy.zip)** from the latest release.
2. Unzip it and drag **NoTouchy.app** into **Applications**.
3. Open it. macOS will warn you because the app isn't notarized (that needs a paid Apple developer account). To open it anyway:
   - **macOS 15 and newer:** click **Done**, then go to **System Settings → Privacy & Security**, scroll down and click **Open Anyway**.
   - **macOS 14:** right-click the app → **Open** → **Open**.
   - **Or, in Terminal:**
     ```bash
     xattr -dr com.apple.quarantine /Applications/NoTouchy.app
     ```

### Build from source

Needs macOS 14+ and Xcode (or the command line tools).

```bash
git clone https://github.com/aliosmanuysal/NoTouchy.git
cd NoTouchy
make install
```

| Command | What it does |
|---|---|
| `make app` | Build `build/NoTouchy.app` |
| `make run` | Build and open it |
| `make install` | Build and copy to `/Applications` |
| `make universal` | Build for Apple Silicon **and** Intel |
| `make previews` | Re-render the screenshots in `docs/` |
| `make icon` | Regenerate the app icon |
| `make clean` | Delete build output |

## 🔐 First launch: one permission

NoTouchy blocks keys with a macOS *event tap*, which needs **Accessibility** access:

1. Open NoTouchy and click **Grant access**.
2. In **System Settings → Privacy & Security → Accessibility**, switch **NoTouchy** on.
3. The setup card disappears. You're good. 🫧

> [!NOTE]
> The app is signed ad-hoc. If you rebuild it yourself, macOS sees a "new" app: switch it off and on again in Accessibility (or remove it with **–** and add it back).

## 🧽 How to use

1. Pick **Keyboard** or **Everything**.
2. Pick a timer (optional in Keyboard mode).
3. Hit **Start cleaning** (or press **⌃⌥⌘L** anywhere).
4. Scrub away.

| Way to unlock | Keyboard mode | Everything mode |
|---|:---:|:---:|
| Press & hold the on-screen button | ✅ | — |
| Timer runs out | ✅ (if set) | ✅ |
| Hold left ⌘ + right ⌘ for 3 s | ✅ | ✅ |

## ❓ FAQ

<details>
<summary><b>Can it block the Touch ID / power button?</b></summary>
<br>
No app can. That button is handled by hardware, and a press locks or sleeps the Mac. Wipe it gently, or wipe it last.
</details>

<details>
<summary><b>What if NoTouchy crashes while my keyboard is locked?</b></summary>
<br>
Your keyboard comes back instantly. The blocker lives inside the NoTouchy process, so macOS removes it the moment the app quits for any reason. If the app ever freezes, macOS switches the blocker off by itself too.
</details>

<details>
<summary><b>Does it record what I type?</b></summary>
<br>
No. NoTouchy has zero network code and never stores <i>which</i> keys you press. It only counts them. The only things it saves are your settings and the all-time counter.
</details>

<details>
<summary><b>Why does the Caps Lock light blink while I clean?</b></summary>
<br>
The Caps Lock state lives in the keyboard hardware, so it can't be fully blocked. NoTouchy remembers how it was and restores it when you unlock.
</details>

<details>
<summary><b>Why does it need Accessibility access?</b></summary>
<br>
macOS only lets apps block keyboard input if you've allowed them under Accessibility. It's the same permission every keyboard tool uses.
</details>

## 🛠️ How it works

NoTouchy installs a `CGEventTap` at the HID level while clean mode is on, and swallows key, modifier and system-defined (media/brightness) events. In Everything mode it also swallows pointer and trackpad-gesture events and detaches the cursor from the mouse. A full-screen SwiftUI overlay sits on every display.

| File | What's inside |
|---|---|
| [`LockEngine.swift`](Sources/NoTouchy/LockEngine.swift) | The event tap: what to swallow, the countdown, the emergency exit, Caps Lock, display sleep |
| [`LockOverlay.swift`](Sources/NoTouchy/LockOverlay.swift) | Full-screen lock windows: counter, ripples, hold-to-unlock, countdown ring |
| [`ContentView.swift`](Sources/NoTouchy/ContentView.swift) | The main window |
| [`System.swift`](Sources/NoTouchy/System.swift) | Accessibility permission, Caps Lock, the ⌃⌥⌘L shortcut |
| [`NoTouchyApp.swift`](Sources/NoTouchy/NoTouchyApp.swift) | App entry, menu bar extra, app delegate |
| [`scripts/`](scripts) | Build script and icon generator |
| [`docs/`](docs) | Website (GitHub Pages) and screenshots |

## 🗺️ Roadmap

- [ ] Localized UI (Türkçe first 🇹🇷)
- [ ] "Screen only" mode for wiping the display
- [ ] Signed and notarized builds
- [ ] Homebrew cask

## 🤝 Contributing

Issues and pull requests are welcome. Found a key NoTouchy doesn't block? [Open an issue](https://github.com/aliosmanuysal/NoTouchy/issues/new) with your Mac model and the key.

## 📄 License

[MIT](LICENSE). Do whatever you want, just keep the license.

---

## 🇹🇷 Türkçe

**NoTouchy**, MacBook'unu silerken klavyeyi (istersen trackpad'i de) kilitleyen ücretsiz ve açık kaynaklı bir macOS uygulaması. Silerken ekranın açılması, Spotlight'ın fırlaması, sesin sonuna kadar açılması derdine son.

- **Keyboard modu:** Bütün tuşlar kilitlenir, trackpad açık kalır. Kilidi açmak için ekrandaki butona trackpad ile 1,5 saniye basılı tut.
- **Everything modu:** Klavye ve trackpad birlikte kilitlenir. Seçtiğin süre (30 sn – 5 dk) dolunca kendiliğinden açılır.
- **Acil çıkış:** Sol ⌘ + sağ ⌘ tuşlarını 3 saniye basılı tut. Her iki modda da çalışır.
- **Kısayol:** Her yerden ⌃⌥⌘L ile başlat.

**Kurulum:** [NoTouchy.zip](https://github.com/aliosmanuysal/NoTouchy/releases/latest/download/NoTouchy.zip)'i indir, uygulamayı Uygulamalar klasörüne sürükle. İlk açılışta macOS uyarı verirse **Sistem Ayarları → Gizlilik ve Güvenlik** bölümünde **Yine de Aç**'a tıkla. Sonra aynı yerde **Erişilebilirlik** listesinden NoTouchy'yi aç.

**Not:** Touch ID / güç tuşu donanım seviyesinde çalıştığı için hiçbir uygulama onu engelleyemez. Onu en son ve hafifçe sil.

<p align="center"><sub>made with 🫧 for crumb-filled keyboards everywhere</sub></p>
