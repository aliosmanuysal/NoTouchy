// NoTouchy site: a MacBook keyboard that counts and swallows whatever you press, like the app.
(() => {
  const NT = window.NT || { lang: "en", t: (key) => key };
  const reduceMotion = matchMedia("(prefers-reduced-motion: reduce)").matches;
  const coarsePointer = matchMedia("(pointer: coarse)").matches;

  const keyboard = document.getElementById("keyboard");
  const mac = document.getElementById("mac");
  const countEl = document.getElementById("count");
  const countLabel = document.getElementById("countLabel");
  const hint = document.getElementById("hint");
  const fmt = new Intl.NumberFormat("en-US");

  // ---- the keyboard: a US MacBook Pro layout on a 14.5-key-wide grid ----
  // [event.code, legend, width in keys, style]
  // styles: "dual" two stacked legends "top|bottom"; "l"/"r" modifier ("symbol|word");
  //         "fk" function key; "touch" Touch ID; "arrow"
  const letters = (s) => [...s].map((c) => [`Key${c}`, c]);
  const rows = [
    [["Escape", "esc", 1.5, "l"],
      ...Array.from({ length: 12 }, (_, i) => [`F${i + 1}`, `F${i + 1}`, 1, "fk"]),
      ["TouchID", "", 1, "touch"]],
    [["Backquote", "~|`", 1, "dual"], ["Digit1", "!|1", 1, "dual"], ["Digit2", "@|2", 1, "dual"],
      ["Digit3", "#|3", 1, "dual"], ["Digit4", "$|4", 1, "dual"], ["Digit5", "%|5", 1, "dual"],
      ["Digit6", "^|6", 1, "dual"], ["Digit7", "&|7", 1, "dual"], ["Digit8", "*|8", 1, "dual"],
      ["Digit9", "(|9", 1, "dual"], ["Digit0", ")|0", 1, "dual"], ["Minus", "_|-", 1, "dual"],
      ["Equal", "+|=", 1, "dual"], ["Backspace", "delete", 1.5, "r"]],
    [["Tab", "tab", 1.5, "l"], ...letters("QWERTYUIOP"),
      ["BracketLeft", "{|[", 1, "dual"], ["BracketRight", "}|]", 1, "dual"], ["Backslash", ["|", "\\"], 1, "dual"]],
    [["CapsLock", "caps lock", 1.75, "l"], ...letters("ASDFGHJKL"),
      ["Semicolon", ":|;", 1, "dual"], ["Quote", "\"|'", 1, "dual"], ["Enter", "return", 1.75, "r"]],
    [["ShiftLeft", "shift", 2.25, "l"], ...letters("ZXCVBNM"),
      ["Comma", "<|,", 1, "dual"], ["Period", ">|.", 1, "dual"], ["Slash", "?|/", 1, "dual"],
      ["ShiftRight", "shift", 2.25, "r"]],
    [["Fn", "fn|globe", 1, "l"], ["ControlLeft", "⌃|control", 1, "l"], ["AltLeft", "⌥|option", 1, "l"],
      ["MetaLeft", "⌘|command", 1.25, "l"], ["Space", "", 5],
      ["MetaRight", "⌘|command", 1.25, "r"], ["AltRight", "⌥|option", 1, "r"], "arrows"],
  ];

  const GLOBE = '<svg class="globe" viewBox="0 0 16 16" aria-hidden="true"><g fill="none" stroke="currentColor" stroke-width="1.2"><circle cx="8" cy="8" r="6.4"/><ellipse cx="8" cy="8" rx="2.8" ry="6.4"/><path d="M1.8 6h12.4M1.8 10h12.4"/></g></svg>';

  const keyEls = new Map();

  function makeKey([code, legend = "", width = 1, style = ""]) {
    const el = document.createElement("div");
    el.className = `key ${style}`.trim();
    el.dataset.code = code;
    if (style !== "arrow") el.style.gridColumn = `span ${Math.round(width * 4)}`;
    if (Array.isArray(legend) || legend.includes("|")) {
      const [top, bottom] = Array.isArray(legend) ? legend : legend.split("|");
      if (style === "dual") {
        for (const text of [top, bottom]) {
          const span = document.createElement("span");
          span.textContent = text;
          el.append(span);
        }
      } else {
        const sym = document.createElement("span");
        sym.className = "sym";
        sym.textContent = top;
        el.append(sym);
        if (bottom === "globe") el.insertAdjacentHTML("beforeend", GLOBE);
        else el.append(bottom);
      }
    } else {
      el.textContent = legend;
    }
    keyEls.set(code, el);
    return el;
  }

  for (const row of rows) {
    for (const key of row) {
      if (key === "arrows") {
        const cluster = document.createElement("div");
        cluster.className = "arrows";
        cluster.append(
          makeKey(["ArrowLeft", "◀", 1, "arrow"]),
          makeKey(["ArrowUp", "▲", 1, "arrow"]),
          makeKey(["ArrowDown", "▼", 1, "arrow"]),
          makeKey(["ArrowRight", "▶", 1, "arrow"]),
        );
        keyboard.append(cluster);
      } else {
        keyboard.append(makeKey(key));
      }
    }
  }

  // ---- counting ----
  let count = 0;
  const firstHint = coarsePointer ? "hint.touch" : "hint.keys";
  let hintKey = firstHint;
  let userPressed = false;
  let hintTimer = 0;

  function setHint(key) {
    hintKey = key;
    if (hint) hint.textContent = NT.t(key);
  }

  function absorb() {
    count += 1;
    countEl.textContent = fmt.format(count);
    countLabel.textContent = count === 1 ? "key absorbed" : "keys absorbed";
    countEl.classList.remove("tick");
    void countEl.offsetWidth;
    countEl.classList.add("tick");
  }

  function userAbsorbed(code) {
    absorb();
    clearTimeout(hintTimer);
    if (code === "TouchID") {
      setHint("hint.touchid");
      hintTimer = setTimeout(() => setHint(userPressed ? "hint.done" : firstHint), 3500);
      return;
    }
    if (!userPressed) {
      userPressed = true;
      setHint("hint.done");
    }
  }

  const press = (el) => el.classList.add("down");
  const release = (el) => el.classList.remove("down");
  const releaseAll = () => keyEls.forEach(release);

  // ---- physical keyboard ----
  let heroVisible = true;
  new IntersectionObserver(([entry]) => { heroVisible = entry.isIntersecting; }, { threshold: 0.3 }).observe(mac);

  const aliases = { IntlBackslash: "Backquote", NumpadEnter: "Enter", OSLeft: "MetaLeft", OSRight: "MetaRight" };
  const passThrough = new Set(["Tab", "PageUp", "PageDown", "Home", "End"]);

  window.addEventListener("keydown", (event) => {
    if (!heroVisible) return;
    const target = event.target;
    if (target.closest?.("input, textarea, select, [contenteditable]")) return;
    const activates = event.key === "Enter" || event.key === " ";
    if (activates && target.closest?.("a, button, summary")) return;

    const el = keyEls.get(aliases[event.code] || event.code);
    if (el) press(el);
    stopGhost();

    // Leave shortcuts (⌘R, ⌘L, ⌃Tab…), Tab and the F-keys to the browser.
    const shortcut = (event.metaKey || event.ctrlKey) && !/^(Meta|Control|OS)/.test(event.code);
    if (shortcut || passThrough.has(event.code) || /^F\d+$/.test(event.code)) {
      if (el && !event.repeat) userAbsorbed(event.code);
      return;
    }
    event.preventDefault();
    if (el && !event.repeat) userAbsorbed(event.code);
  });

  window.addEventListener("keyup", (event) => {
    const el = keyEls.get(aliases[event.code] || event.code);
    if (el) release(el);
    // With ⌘ held, macOS browsers skip the other keys' keyup events.
    if (event.key === "Meta") releaseAll();
  });
  window.addEventListener("blur", releaseAll);

  // ---- clicks and taps ----
  keyboard.addEventListener("pointerdown", (event) => {
    const el = event.target.closest(".key");
    if (!el) return;
    event.preventDefault();
    stopGhost();
    press(el);
    userAbsorbed(el.dataset.code);
    const up = () => {
      release(el);
      el.removeEventListener("pointerup", up);
      el.removeEventListener("pointerleave", up);
      el.removeEventListener("pointercancel", up);
    };
    el.addEventListener("pointerup", up);
    el.addEventListener("pointerleave", up);
    el.addEventListener("pointercancel", up);
  });

  // ---- one short typing demo on load ----
  const ghostTimers = [];
  function stopGhost() {
    ghostTimers.splice(0).forEach(clearTimeout);
  }
  if (!reduceMotion) {
    [..."CLEAN"].forEach((letter, i) => {
      const el = keyEls.get(`Key${letter}`);
      ghostTimers.push(setTimeout(() => { press(el); absorb(); }, 900 + i * 170));
      ghostTimers.push(setTimeout(() => release(el), 900 + i * 170 + 110));
    });
  }

  // ---- copy button ----
  const copyBtn = document.getElementById("copyBtn");
  let copyKey = "copy";
  copyBtn?.addEventListener("click", async () => {
    try {
      await navigator.clipboard.writeText(document.getElementById("buildCmd").textContent);
      copyKey = "copied";
      copyBtn.textContent = NT.t(copyKey);
      setTimeout(() => { copyKey = "copy"; copyBtn.textContent = NT.t(copyKey); }, 1800);
    } catch (e) { /* clipboard blocked: the text is still selectable */ }
  });

  // ---- header hairline once the page scrolls ----
  const header = document.getElementById("siteHeader");
  const onScroll = () => header?.classList.toggle("scrolled", scrollY > 8);
  addEventListener("scroll", onScroll, { passive: true });
  onScroll();

  // ---- language ----
  function localize() {
    setHint(hintKey);
    if (copyBtn) copyBtn.textContent = NT.t(copyKey);
  }
  document.addEventListener("nt:lang", localize);
  localize();
})();
