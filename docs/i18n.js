// NoTouchy site translations. English lives in index.html; this file holds Turkish
// and switches between the two. The <head> script has already chosen the language.
// Names of the app's own buttons (Start cleaning, Grant access) stay in English,
// because that is what the app shows. macOS settings use Apple's Turkish names.
(() => {
  const TR = {
    "meta.title": "NoTouchy: Temizlerken Mac klavyenizi kilitleyin",
    "meta.description": "Ücretsiz ve açık kaynaklı bir macOS uygulaması. MacBook'unuzu temizlerken klavyeyi ve trackpad'i kilitler; hiçbir şey açılmaz, değişmez ya da yazılmaz.",

    "skip": "İçeriğe geç",
    "nav.label": "Ana menü",
    "nav.modes": "Modlar",
    "nav.install": "Kurulum",
    "nav.faq": "SSS",
    "nav.download": "İndir",
    "lang.label": "Dil",

    "hero.title": "Her tuşu silin. Hiçbir şey olmaz.",
    "hero.lede": "NoTouchy, temizlik sırasında Mac'inizin klavyesini (isterseniz trackpad'i de) kilitler. Uygulama açılmaz, kısayol çalışmaz, ses ve parlaklık değişmez, sohbete yanlışlıkla bir şey yazılmaz.",
    "hero.download": "macOS için indir",
    "hero.source": "GitHub'da kaynak kod",
    "hero.fine": "Ücretsiz ve açık kaynak (MIT). Sürüm 1.0, 1,6 MB. macOS 14 veya üstü, Apple silicon ve Intel.",

    "modes.title": "İki mod",
    "modes.intro": "Uygulama penceresinden ya da menü çubuğundan birini seçip <strong>Start cleaning</strong>'e tıklayın.",
    "modes.kb.title": "Yalnızca klavye",
    "modes.kb.body": "Medya, parlaklık ve fn/Globe dahil bütün tuşlar engellenir. Trackpad çalışmaya devam eder. Kilidi ekrandaki düğmeye 1,5 saniye basılı tutarak açarsınız; trackpad'i silerken yanlışlıkla açılmaz.",
    "modes.kb.alt": "Yalnızca klavye modunda NoTouchy kilit ekranı: tuş sayacı ve basılı tutarak açılan kilit düğmesi",
    "modes.all.title": "Klavye ve trackpad",
    "modes.all.body": "İkisi birlikte kilitlenir, imleç yerinden oynamaz. Seçtiğiniz süre (30 saniye ya da 1, 2 veya 5 dakika) dolunca kilit kendiliğinden açılır.",
    "modes.all.alt": "Klavye ve trackpad modunda NoTouchy kilit ekranı ve geri sayım halkası",

    "exits.title": "Üç çıkış yolu",
    "exits.note": "NoTouchy kapanırsa ya da çökerse klavyeniz hemen geri gelir. Kilit yalnızca uygulama çalışırken vardır.",
    "exits.hold.title": "Düğmeyi basılı tutun",
    "exits.hold.body": "Kilit açma düğmesini 1,5 saniye basılı tutun. Yalnızca klavye kilitliyken kullanılabilir.",
    "exits.timer.title": "Sürenin dolmasını bekleyin",
    "exits.timer.body": "Trackpad kilitliyken süre her zaman vardır, diğer modda isteğe bağlıdır.",
    "exits.cmd.title": "İki <kbd>⌘</kbd> tuşunu 3 saniye basılı tutun",
    "exits.cmd.body": "Acil çıkış. Sol ve sağ Command birlikte, başka tuş olmadan. İki modda da çalışır.",

    "details.title": "Ayrıntılar",
    "details.dust.title": "Tozu gösterir",
    "details.dust.body": "Kilit ekranı neredeyse siyahtır; ekrandaki leke ve parmak izleri hemen göze çarpar. Tek tıkla beyaza geçer.",
    "details.caps.title": "Caps Lock bozulmaz",
    "details.caps.body": "Klavye, tuş engellense bile Caps Lock'u donanımda değiştirir. NoTouchy iş bitince onu eski hâline getirir.",
    "details.awake.title": "Ekran açık kalır",
    "details.awake.body": "Temizlik sırasında ekran kararmaz, uykuya geçmez.",
    "details.screens.title": "Bütün ekranlar",
    "details.screens.body": "Harici monitörler de kaplanır.",
    "details.start.title": "Her yerden başlatın",
    "details.start.body": "<kbd>⌃</kbd><kbd>⌥</kbd><kbd>⌘</kbd><kbd>L</kbd> tuşlarına basın ya da menü çubuğundaki simgeyi kullanın.",
    "details.privacy.title": "Sayar, kaydetmez",
    "details.privacy.body": "İnternete bağlanmaz, kayıt tutmaz. Kaç tuşa bastığınızı bilir, hangilerine bastığınızı bilmez.",

    "install.title": "Kurulum",
    "install.intro": "Yaklaşık bir dakika, yalnızca bir kez.",
    "install.shot.alt": "İki mod, otomatik kilit açma süreleri ve Start cleaning düğmesiyle NoTouchy penceresi",
    "install.s1.title": "İndirip Uygulamalar'a taşıyın",
    "install.s1.body": "<a href=\"https://github.com/aliosmanuysal/NoTouchy/releases/latest/download/NoTouchy.zip\">NoTouchy.zip</a> dosyasını indirip açın ve <strong>NoTouchy</strong>'yi Uygulamalar klasörüne sürükleyin.",
    "install.s2.title": "İlk kez açın",
    "install.s2.body": "NoTouchy Apple tarafından notarize edilmediği için macOS önce onay ister. macOS 15 ve sonrasında <strong>Bitti</strong>'ye tıklayın, ardından <strong>Sistem Ayarları → Gizlilik ve Güvenlik</strong> bölümünü açıp <strong>Yine de Aç</strong>'a tıklayın. macOS 14'te uygulamaya sağ tıklayıp <strong>Aç</strong>'ı seçin.",
    "install.s3.title": "Erişilebilirlik izni verin",
    "install.s3.body": "NoTouchy'de <strong>Grant access</strong>'e tıklayın ve <strong>Gizlilik ve Güvenlik → Erişilebilirlik</strong> altında NoTouchy'yi açın. macOS, bir uygulamanın tuşları engellemesine yalnızca bu izinle izin verir.",
    "install.build": "Kendiniz derlemeyi mi tercih edersiniz? Xcode gerekir.",

    "faq.title": "Sık sorulan sorular",
    "faq.touchid.q": "Touch ID düğmesini engelleyebilir mi?",
    "faq.touchid.a": "Hiçbir uygulama engelleyemez. Bu düğme donanım tarafından yönetilir; basarsanız Mac kilitlenir ya da uyur. En son ve hafifçe silin.",
    "faq.wrong.q": "Kilitliyken bir sorun çıkarsa ne olur?",
    "faq.wrong.a": "Sol ve sağ <kbd>⌘</kbd> tuşlarını birlikte 3 saniye basılı tutun. Uygulama kapanır ya da çökerse macOS kilidi hemen kaldırır.",
    "faq.record.q": "Yazdıklarımı kaydediyor mu?",
    "faq.record.a": "Hayır. Ekrandaki sayı için basışları sayar, hangi tuşa basıldığına bakmaz. Ağ kodu yoktur; isterseniz kaynak kodunu GitHub'da inceleyebilirsiniz.",
    "faq.caps.q": "Caps Lock ışığı neden değişiyor?",
    "faq.caps.a": "Klavye, Caps Lock'u herhangi bir uygulama basışı görmeden önce donanımda değiştirir. NoTouchy kilidi açtığınızda eski hâline getirir.",
    "faq.safe.q": "macOS uygulamayı doğrulayamadığını söylüyor. Güvenli mi?",
    "faq.safe.a": "Bu uyarı, uygulama notarize edilmediği için çıkar; bunun için ücretli bir Apple geliştirici hesabı gerekir. Kodun tamamı GitHub'da ve uygulamayı tek komutla kendiniz de derleyebilirsiniz.",
    "faq.macs.q": "Hangi Mac'lerde çalışır?",
    "faq.macs.a": "macOS 14 Sonoma veya üstü yüklü her Mac'te; Apple silicon ya da Intel fark etmez. İndirilen dosya ikisini de destekler.",

    "footer.license": "NoTouchy, MIT lisansıyla ücretsiz ve açık kaynaklıdır.",
    "footer.label": "Proje",
    "footer.source": "Kaynak kod",
    "footer.releases": "Sürümler",
    "footer.bug": "Hata bildir",
    "footer.support": "Destek ol",
    "footer.author": "<a href=\"https://aliosman.dev/\" rel=\"me\">Ali Osman Uysal</a> tarafından geliştirildi",
    "social.web": "Web sitesi: aliosman.dev",
    "social.label": "Ali Osman Uysal ile iletişim",
    "social.email": "E-posta: aliosmanuysall@gmail.com",

    "support.title": "NoTouchy'ye destek olun",
    "support.body": "NoTouchy ücretsizdir ve reklam içermez; böyle de kalacak. İşinize yaradıysa geliştirilmesine destek olabilirsiniz.",
    "support.coffee": "Tek seferlik destek",
    "support.patreon": "Aylık destek",
    "bmc.message": "Bir kahve ısmarla 😉",
    "bmc.description": "Buy Me a Coffee'de bana destek ol!",
  };

  // Text that app.js writes at runtime.
  const RUNTIME = {
    en: {
      "hint.keys": "Try it: press any key on your keyboard. It's counted and blocked, just like in the app.",
      "hint.touch": "Tap any key. It's counted and blocked, just like in the app.",
      "hint.done": "Nothing reached the page. That's the idea.",
      "hint.touchid": "No app can block Touch ID. Wipe it last.",
      "copy": "Copy",
      "copied": "Copied",
    },
    tr: {
      "hint.keys": "Deneyin: klavyenizde herhangi bir tuşa basın. Uygulamadaki gibi sayılır ve engellenir.",
      "hint.touch": "Herhangi bir tuşa dokunun. Uygulamadaki gibi sayılır ve engellenir.",
      "hint.done": "Sayfaya hiçbir şey ulaşmadı. Amaç da bu.",
      "hint.touchid": "Touch ID'yi hiçbir uygulama engelleyemez. En son onu silin.",
      "copy": "Kopyala",
      "copied": "Kopyalandı",
    },
  };

  const root = document.documentElement;
  const metaDescription = document.querySelector('meta[name="description"]');
  const english = { "meta.title": document.title, "meta.description": metaDescription.content };

  // Remember the English text of every translatable element, so switching back needs no reload.
  const targets = [...document.querySelectorAll("[data-i18n], [data-i18n-attr]")].map((el) => {
    const attrs = (el.dataset.i18nAttr || "").split(";").filter(Boolean).map((pair) => {
      const [name, key] = pair.split(":");
      return { name, key, english: el.getAttribute(name) };
    });
    return { el, key: el.dataset.i18n, html: el.dataset.i18n ? el.innerHTML : null, attrs };
  });

  function apply(lang) {
    const dict = lang === "tr" ? TR : {};
    for (const { el, key, html, attrs } of targets) {
      if (key) el.innerHTML = dict[key] ?? html;
      for (const attr of attrs) el.setAttribute(attr.name, dict[attr.key] ?? attr.english);
    }
    document.title = dict["meta.title"] ?? english["meta.title"];
    metaDescription.content = dict["meta.description"] ?? english["meta.description"];
    root.lang = lang;
    for (const button of document.querySelectorAll("[data-set-lang]")) {
      button.setAttribute("aria-pressed", String(button.dataset.setLang === lang));
    }
    NT.lang = lang;
    document.dispatchEvent(new CustomEvent("nt:lang", { detail: { lang } }));
    root.removeAttribute("data-i18n-pending");
  }

  const NT = (window.NT = {
    lang: root.lang === "tr" ? "tr" : "en",
    t: (key) => RUNTIME[NT.lang][key] ?? RUNTIME.en[key] ?? key,
    setLang(lang) {
      try { localStorage.setItem("lang", lang); } catch (e) { /* private mode */ }
      apply(lang);
    },
  });

  document.addEventListener("click", (event) => {
    const button = event.target.closest("[data-set-lang]");
    if (button && button.dataset.setLang !== NT.lang) NT.setLang(button.dataset.setLang);
  });

  apply(NT.lang);
})();
