<p align="center">
  <img src="docs/banner.png" alt="NoTouchy: lock your Mac's keyboard while you clean it" width="100%">
</p>

<p align="center">
  <a href="https://github.com/aliosmanuysal/NoTouchy/releases/latest"><img src="https://img.shields.io/github/v/release/aliosmanuysal/NoTouchy?label=release&color=5b3fd9" alt="Latest release"></a>
  <a href="https://github.com/aliosmanuysal/NoTouchy/releases"><img src="https://img.shields.io/github/downloads/aliosmanuysal/NoTouchy/total?color=5b3fd9" alt="Downloads"></a>
  <img src="https://img.shields.io/badge/macOS-14%2B-5b3fd9?logo=apple&logoColor=white" alt="macOS 14 or later">
  <img src="https://img.shields.io/badge/Apple%20silicon%20%2B%20Intel-universal-5b3fd9" alt="Universal app for Apple silicon and Intel">
  <a href="LICENSE"><img src="https://img.shields.io/github/license/aliosmanuysal/NoTouchy?color=5b3fd9" alt="MIT license"></a>
</p>

<p align="center">
  <a href="https://github.com/aliosmanuysal/NoTouchy/releases/latest/download/NoTouchy.zip"><b>Download</b></a>
  &nbsp;&nbsp;|&nbsp;&nbsp;
  <a href="https://aliosmanuysal.github.io/NoTouchy/">Website</a>
  &nbsp;&nbsp;|&nbsp;&nbsp;
  <a href="#support-the-project">Support the project</a>
  &nbsp;&nbsp;|&nbsp;&nbsp;
  <a href="#türkçe">Türkçe</a>
</p>

---

**NoTouchy** locks your Mac's keyboard, and the trackpad if you want, while you clean it. No apps open, no shortcuts fire, volume and brightness stay put, and nothing gets typed into a chat. It's free, open source and small, with no account and no network access.

## Contents

- [Features](#features)
- [Screenshots](#screenshots)
- [Install](#install)
- [Usage](#usage)
- [FAQ](#faq)
- [How it works](#how-it-works)
- [Support the project](#support-the-project)
- [Contributing](#contributing)
- [License](#license)

## Features

- **Two modes.** Lock only the keyboard, or the keyboard and the trackpad together.
- **Every key is blocked:** letters, modifiers, F-keys, brightness, volume, media, Spotlight, Dictation and fn/Globe.
- **Hold to unlock.** In keyboard-only mode you unlock by holding the on-screen button for 1.5 seconds, so a wipe across the trackpad can't open it by accident.
- **Auto-unlock timer.** 30 seconds, 1, 2 or 5 minutes. Always on when the trackpad is locked, optional otherwise.
- **Emergency exit.** Hold left <kbd>⌘</kbd> and right <kbd>⌘</kbd> together for 3 seconds. Works in both modes.
- **Shows the dust.** The lock screen is nearly black, so smudges on the display stand out. One click switches it to white.
- **Leaves things as they were.** Caps Lock is restored afterwards, the display doesn't sleep while you clean, and external monitors are covered too.
- **Start from anywhere** with <kbd>⌃</kbd><kbd>⌥</kbd><kbd>⌘</kbd><kbd>L</kbd> or the menu bar icon.
- **Private.** No network code and no logs. It counts key presses, never which keys.

## Screenshots

<table>
  <tr>
    <td width="36%" valign="top">
      <img src="docs/main-window.png" alt="The NoTouchy window with the two modes and the Start cleaning button">
      <p align="center"><sub>Pick a mode and a timer, then start.</sub></p>
    </td>
    <td valign="top">
      <img src="docs/lock-keyboard.png" alt="Lock screen in keyboard-only mode">
      <p align="center"><sub>Keyboard only: hold the button to unlock.</sub></p>
      <img src="docs/lock-everything.png" alt="Lock screen with the keyboard and trackpad locked">
      <p align="center"><sub>Keyboard and trackpad: unlocks when the timer runs out.</sub></p>
    </td>
  </tr>
</table>

## Install

### Download

1. Download **[NoTouchy.zip](https://github.com/aliosmanuysal/NoTouchy/releases/latest/download/NoTouchy.zip)** from the latest release. It's a universal app for Apple silicon and Intel and needs macOS 14 or later.
2. Unzip it and drag **NoTouchy** into your **Applications** folder.
3. Open it. The app isn't notarized (that requires a paid Apple developer account), so macOS asks first:
   - **macOS 15 or later:** click **Done**, then go to **System Settings → Privacy & Security**, scroll down and click **Open Anyway**.
   - **macOS 14:** right-click the app and choose **Open**, then **Open** again.
   - **Or in Terminal:**
     ```bash
     xattr -dr com.apple.quarantine /Applications/NoTouchy.app
     ```
4. Click **Grant access** in NoTouchy and turn it on under **System Settings → Privacy & Security → Accessibility**. macOS only lets an app block keys with this permission.

> [!NOTE]
> The app is signed ad hoc. If you build it yourself, macOS treats each build as a new app: turn NoTouchy off and on again in Accessibility, or remove it with **–** and add it back.

### Build from source

Requires macOS 14 or later and Xcode or the Xcode command line tools.

```bash
git clone https://github.com/aliosmanuysal/NoTouchy.git
cd NoTouchy
make install
```

| Command | What it does |
|---|---|
| `make app` | Build `build/NoTouchy.app` |
| `make run` | Build and open it |
| `make install` | Build and copy it to `/Applications` |
| `make universal` | Build for Apple silicon and Intel |
| `make previews` | Re-render the app screenshots in `docs/` |
| `make banner` | Re-render `docs/banner.png` from the website's design (needs Chrome) |
| `make icon` | Regenerate the app icon |
| `make clean` | Delete the build output |

## Usage

1. Choose **Keyboard** (keyboard only) or **Everything** (keyboard and trackpad).
2. Choose a timer. It's optional in keyboard-only mode.
3. Click **Start cleaning**, or press <kbd>⌃</kbd><kbd>⌥</kbd><kbd>⌘</kbd><kbd>L</kbd> anywhere.
4. Clean.

| Way to unlock | Keyboard only | Keyboard and trackpad |
|---|:---:|:---:|
| Hold the on-screen button for 1.5 s | Yes | No |
| Let the timer run out | If set | Yes |
| Hold left ⌘ and right ⌘ for 3 s | Yes | Yes |

## FAQ

<details>
<summary><b>Can it block the Touch ID button?</b></summary>
<br>
No app can. That button is handled by the hardware, and pressing it locks or sleeps your Mac. Wipe it last, gently.
</details>

<details>
<summary><b>What if NoTouchy crashes while the keyboard is locked?</b></summary>
<br>
Your keyboard comes back right away. The lock lives inside the NoTouchy process, so macOS removes it the moment the app quits for any reason. If the app ever stops responding, macOS switches the lock off by itself too.
</details>

<details>
<summary><b>Does it record what I type?</b></summary>
<br>
No. NoTouchy has no network code and never stores which keys you press; it only counts them. The only things it saves are your settings and the all-time counter.
</details>

<details>
<summary><b>Why does the Caps Lock light change while I clean?</b></summary>
<br>
The keyboard toggles Caps Lock in hardware before any app sees the press, so it can't be fully blocked. NoTouchy remembers how it was and restores it when you unlock.
</details>

<details>
<summary><b>Why does it need Accessibility access?</b></summary>
<br>
macOS only lets an app block keyboard input if you've allowed it under Accessibility. Every keyboard utility uses the same permission.
</details>

<details>
<summary><b>macOS says it can't verify the app. Is it safe?</b></summary>
<br>
The warning appears because the app isn't notarized, which requires a paid Apple developer account. All of the code is in this repository, and you can build the app yourself with one command.
</details>

## How it works

While clean mode is on, NoTouchy installs a `CGEventTap` at the HID level and swallows key, modifier and system-defined (media and brightness) events. With the trackpad locked, it also swallows pointer and gesture events and detaches the cursor from the mouse. A full-screen SwiftUI overlay covers every display.

| File | What's inside |
|---|---|
| [`LockEngine.swift`](Sources/NoTouchy/LockEngine.swift) | The event tap: what gets blocked, the timer, the emergency exit, Caps Lock and display sleep |
| [`LockOverlay.swift`](Sources/NoTouchy/LockOverlay.swift) | The full-screen lock windows: counter, hold-to-unlock button, countdown ring |
| [`ContentView.swift`](Sources/NoTouchy/ContentView.swift) | The main window |
| [`System.swift`](Sources/NoTouchy/System.swift) | Accessibility permission, Caps Lock, the ⌃⌥⌘L shortcut |
| [`NoTouchyApp.swift`](Sources/NoTouchy/NoTouchyApp.swift) | App entry point, menu bar item, app delegate |
| [`scripts/`](scripts) | Build, icon and banner scripts |
| [`docs/`](docs) | The website (GitHub Pages) and screenshots |

### Roadmap

- [ ] Localized app (Turkish first)
- [ ] A screen-only mode for wiping the display
- [ ] Signed and notarized builds
- [ ] Homebrew cask

## Support the project

NoTouchy is free and has no ads, and it will stay that way. If it saved you from a stray keystroke, you can support its development:

<p>
  <a href="https://buymeacoffee.com/aliosmanuysal"><img src="https://img.shields.io/badge/Buy%20me%20a%20coffee-FF813F?style=for-the-badge&logo=buymeacoffee&logoColor=white" alt="Buy me a coffee"></a>
  <a href="https://www.patreon.com/cw/aliosmanuysal"><img src="https://img.shields.io/badge/Support%20on%20Patreon-F96854?style=for-the-badge&logo=patreon&logoColor=white" alt="Support on Patreon"></a>
</p>

Starring the repository and telling a friend helps too.

## Contributing

Issues and pull requests are welcome. Found a key NoTouchy doesn't block? [Open an issue](https://github.com/aliosmanuysal/NoTouchy/issues/new) with your Mac model and the key.

## License

[MIT](LICENSE).

---

## Türkçe

**NoTouchy**, temizlik sırasında Mac'inizin klavyesini (isterseniz trackpad'i de) kilitleyen ücretsiz ve açık kaynaklı bir macOS uygulamasıdır. Uygulama açılmaz, kısayol çalışmaz, ses ve parlaklık değişmez, sohbete yanlışlıkla bir şey yazılmaz. Hesap gerektirmez, internete bağlanmaz.

[Web sitesi (Türkçe)](https://aliosmanuysal.github.io/NoTouchy/?lang=tr) &nbsp;|&nbsp; [İndir](https://github.com/aliosmanuysal/NoTouchy/releases/latest/download/NoTouchy.zip)

### Özellikler

- **İki mod:** Yalnızca klavyeyi ya da klavyeyle trackpad'i birlikte kilitleyin.
- **Bütün tuşlar engellenir:** harfler, değiştirici tuşlar, F tuşları, parlaklık, ses, medya, Spotlight, Dikte ve fn/Globe.
- **Basılı tutarak açma:** Yalnızca klavye modunda kilidi ekrandaki düğmeye 1,5 saniye basılı tutarak açarsınız; trackpad'i silerken yanlışlıkla açılmaz.
- **Otomatik açılma:** 30 saniye ya da 1, 2 veya 5 dakika. Trackpad kilitliyken süre her zaman vardır, diğer modda isteğe bağlıdır.
- **Acil çıkış:** Sol ve sağ <kbd>⌘</kbd> tuşlarını birlikte 3 saniye basılı tutun. İki modda da çalışır.
- **Tozu gösterir:** Kilit ekranı neredeyse siyahtır, ekrandaki lekeler hemen görünür. Tek tıkla beyaza geçer.
- **Her şeyi olduğu gibi bırakır:** Caps Lock eski hâline döner, temizlik sırasında ekran uykuya geçmez, harici monitörler de kaplanır.
- **Her yerden başlatın:** <kbd>⌃</kbd><kbd>⌥</kbd><kbd>⌘</kbd><kbd>L</kbd> ya da menü çubuğundaki simge.
- **Gizlilik:** Ağ kodu ve kayıt yoktur. Kaç tuşa bastığınızı sayar, hangilerine bastığınızı bilmez.

### Kurulum

1. **[NoTouchy.zip](https://github.com/aliosmanuysal/NoTouchy/releases/latest/download/NoTouchy.zip)** dosyasını indirin. Apple silicon ve Intel'de çalışır, macOS 14 veya üstü gerekir.
2. Dosyayı açın ve **NoTouchy**'yi **Uygulamalar** klasörüne sürükleyin.
3. Uygulamayı açın. Apple tarafından notarize edilmediği için macOS önce onay ister:
   - **macOS 15 ve sonrası:** **Bitti**'ye tıklayın, ardından **Sistem Ayarları → Gizlilik ve Güvenlik** bölümünde aşağı kaydırıp **Yine de Aç**'a tıklayın.
   - **macOS 14:** Uygulamaya sağ tıklayıp **Aç**'ı, sonra yine **Aç**'ı seçin.
   - **Ya da Terminal'de:** `xattr -dr com.apple.quarantine /Applications/NoTouchy.app`
4. NoTouchy'de **Grant access**'e tıklayın ve **Sistem Ayarları → Gizlilik ve Güvenlik → Erişilebilirlik** altında NoTouchy'yi açın. macOS, tuşları engellemeye yalnızca bu izinle izin verir.

### Kullanım

1. **Keyboard** (yalnızca klavye) ya da **Everything** (klavye ve trackpad) modunu seçin.
2. Bir süre seçin. Yalnızca klavye modunda isteğe bağlıdır.
3. **Start cleaning**'e tıklayın ya da her yerden <kbd>⌃</kbd><kbd>⌥</kbd><kbd>⌘</kbd><kbd>L</kbd> tuşlarına basın.
4. Temizleyin.

**Not:** Touch ID düğmesi donanım tarafından yönetildiği için hiçbir uygulama onu engelleyemez. En son ve hafifçe silin.

### Destek olun

NoTouchy ücretsizdir ve reklam içermez; böyle de kalacak. İşinize yaradıysa geliştirilmesine destek olabilirsiniz:

<p>
  <a href="https://buymeacoffee.com/aliosmanuysal"><img src="https://img.shields.io/badge/B%C4%B0R%20KAHVE%20ISMARLA-FF813F?style=for-the-badge&logo=buymeacoffee&logoColor=white" alt="Bir kahve ısmarla"></a>
  <a href="https://www.patreon.com/cw/aliosmanuysal"><img src="https://img.shields.io/badge/Patreon'da%20destekle-F96854?style=for-the-badge&logo=patreon&logoColor=white" alt="Patreon'da destekle"></a>
</p>

Depoya yıldız vermek ve bir arkadaşınıza önermek de çok yardımcı olur.
