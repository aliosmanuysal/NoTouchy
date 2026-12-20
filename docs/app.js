// NoTouchy website: the hero keyboard absorbs whatever you press, like the app does.
(() => {
  const reduceMotion = matchMedia("(prefers-reduced-motion: reduce)").matches;
  const keyboard = document.getElementById("keyboard");
  const laptop = document.getElementById("laptop");
  const bubbles = document.getElementById("bubbles");
  const rings = document.getElementById("rings");
  const countEl = document.getElementById("count");
  const countLabel = document.getElementById("countLabel");
  const quipEl = document.getElementById("quip");
  const hint = document.getElementById("hint");
  const fmt = new Intl.NumberFormat("en-US");
  if (matchMedia("(pointer: coarse)").matches) hint.textContent = "Tap any key. It gets absorbed.";

  // ---- build a MacBook keyboard ----
  // [event.code, label ("top|bottom" for two legends), width in key units, alignment]
  const letters = (s) => [...s].map((c) => [`Key${c}`, c]);
  const rows = [
    [["Escape", "esc", 1.5, "l"],
      ...Array.from({ length: 12 }, (_, i) => [`F${i + 1}`, `F${i + 1}`]),
      ["TouchID", "", 1, "touch"]],
    [["Backquote", "~|`"], ["Digit1", "!|1"], ["Digit2", "@|2"], ["Digit3", "#|3"], ["Digit4", "$|4"],
      ["Digit5", "%|5"], ["Digit6", "^|6"], ["Digit7", "&|7"], ["Digit8", "*|8"], ["Digit9", "(|9"],
      ["Digit0", ")|0"], ["Minus", "_|-"], ["Equal", "+|="], ["Backspace", "delete", 1.5, "r"]],
    [["Tab", "tab", 1.5, "l"], ...letters("QWERTYUIOP"),
      ["BracketLeft", "{|["], ["BracketRight", "}|]"], ["Backslash", "\\"]],
    [["CapsLock", "caps lock", 1.75, "l"], ...letters("ASDFGHJKL"),
      ["Semicolon", ":|;"], ["Quote", "\"|'"], ["Enter", "return", 1.75, "r"]],
    [["ShiftLeft", "shift", 2.25, "l"], ...letters("ZXCVBNM"),
      ["Comma", "<|,"], ["Period", ">|."], ["Slash", "?|/"], ["ShiftRight", "shift", 2.25, "r"]],
    [["Fn", "🌐︎|fn", 1, "l"], ["ControlLeft", "⌃|control", 1, "l"], ["AltLeft", "⌥|option", 1, "l"],
      ["MetaLeft", "⌘|command", 1.25, "l"], ["Space", "", 5],
      ["MetaRight", "⌘|command", 1.25, "r"], ["AltRight", "⌥|option", 1, "r"], "arrows"],
  ];

  const keyEls = new Map();

  function makeKey([code, label = "", width = 1, align = ""]) {
    const el = document.createElement("div");
    el.className = `key ${align}`.trim();
    el.style.setProperty("--w", width);
    el.dataset.code = code;
    const [top, bottom] = label.includes("|") ? label.split("|") : [label, null];
    if (bottom !== null) {
      el.innerHTML = `<span class="sym"></span><span class="word"></span>`;
      el.firstChild.textContent = top;
      el.lastChild.textContent = bottom;
    } else {
      el.textContent = top;
    }
    keyEls.set(code, el);
    return el;
  }

  rows.forEach((row, index) => {
    const rowEl = document.createElement("div");
    rowEl.className = index === 0 ? "row fn" : "row";
    for (const key of row) {
      if (key === "arrows") {
        const cluster = document.createElement("div");
        cluster.className = "arrows";
        const upDown = document.createElement("div");
        upDown.className = "ud";
        upDown.append(makeKey(["ArrowUp", "▲"]), makeKey(["ArrowDown", "▼"]));
        cluster.append(makeKey(["ArrowLeft", "◀"]), upDown, makeKey(["ArrowRight", "▶"]));
        rowEl.append(cluster);
      } else {
        rowEl.append(makeKey(key));
      }
    }
    keyboard.append(rowEl);
  });

  // ---- the screen ----
  const quips = [
    "go ahead, smash it.",
    "wipe like nobody's watching.",
    "your keys can't hurt anyone now.",
    "dust has left the chat.",
    "scrub-a-dub-dub.",
    "crumbs: evicted.",
    "spill-proof (emotionally).",
    "this is a no-typing zone.",
  ];
  let quipIndex = 0;
  let quipHold = 0;
  setInterval(() => {
    if (Date.now() < quipHold) return;
    quipIndex = (quipIndex + 1) % quips.length;
    quipEl.textContent = quips[quipIndex];
  }, 4500);

  let count = 0;
  let userPressed = false;

  function absorb(el) {
    count += 1;
    countEl.textContent = fmt.format(count);
    countLabel.textContent = count === 1 ? "key absorbed" : "keys absorbed";
    countEl.classList.remove("bump");
    void countEl.offsetWidth;
    countEl.classList.add("bump");
    if (!reduceMotion) {
      ripple();
      if (el) bubble(el);
    }
  }

  function ripple() {
    const ring = document.createElement("span");
    ring.className = "ring";
    ring.style.setProperty("--a", `${Math.random() * 360}deg`);
    rings.append(ring);
    ring.addEventListener("animationend", () => ring.remove());
    while (rings.childElementCount > 14) rings.firstChild.remove();
  }

  function bubble(el) {
    const box = laptop.getBoundingClientRect();
    const key = el.getBoundingClientRect();
    const b = document.createElement("span");
    const size = 14 + Math.random() * 22;
    b.className = "bubble";
    b.style.left = `${key.left - box.left + key.width / 2}px`;
    b.style.top = `${key.top - box.top + key.height / 3}px`;
    b.style.setProperty("--s", `${size}px`);
    b.style.setProperty("--dx", `${(Math.random() - 0.5) * 90}px`);
    b.style.setProperty("--dy", `${-(110 + Math.random() * 160)}px`);
    b.style.setProperty("--t", `${1.3 + Math.random() * 0.9}s`);
    bubbles.append(b);
    b.addEventListener("animationend", () => b.remove());
    while (bubbles.childElementCount > 40) bubbles.firstChild.remove();
  }

  function press(el) {
    if (el) el.classList.add("down");
    absorb(el);
    if (el && el.dataset.code === "TouchID") {
      quipEl.textContent = "touch id? nobody can block that one.";
      quipHold = Date.now() + 4000;
    }
  }

  function release(el) {
    if (el) el.classList.remove("down");
  }

  function releaseAll() {
    keyboard.querySelectorAll(".key.down").forEach((k) => k.classList.remove("down"));
  }

  function noteUserPress() {
    if (userPressed) return;
    userPressed = true;
    hint.textContent = "See? Nothing happened. That's the whole idea.";
  }

  // ---- real keyboard ----
  let heroVisible = true;
  new IntersectionObserver(([entry]) => { heroVisible = entry.isIntersecting; }, { threshold: 0.35 })
    .observe(laptop);

  const interactive = "a, button, summary, input, textarea, select, [contenteditable]";

  document.addEventListener("keydown", (e) => {
    if (!heroVisible) return;
    const onControl = e.target instanceof Element && e.target.closest(interactive);
    const passThrough = e.key === "Tab" || e.metaKey || e.ctrlKey || onControl || /^F\d+$/.test(e.code);
    if (!passThrough) e.preventDefault(); // keep space and arrows from scrolling away mid-smash
    if (e.repeat) return;
    noteUserPress();
    press(keyEls.get(e.code) || null);
  });

  document.addEventListener("keyup", (e) => {
    release(keyEls.get(e.code));
    // macOS browsers skip key-up for keys pressed while ⌘ is held.
    if (e.key === "Meta") releaseAll();
  });
  window.addEventListener("blur", releaseAll);

  // ---- taps and clicks on the drawn keys ----
  keyboard.addEventListener("pointerdown", (e) => {
    const el = e.target.closest(".key");
    if (!el) return;
    e.preventDefault();
    noteUserPress();
    press(el);
    const up = () => { release(el); window.removeEventListener("pointerup", up); window.removeEventListener("pointercancel", up); };
    window.addEventListener("pointerup", up);
    window.addEventListener("pointercancel", up);
  });

  // ---- a little self-demo on load ----
  if (!reduceMotion) {
    const word = ["KeyS", "KeyM", "KeyA", "KeyS", "KeyH"];
    setTimeout(() => {
      word.forEach((code, i) => {
        setTimeout(() => {
          if (userPressed) return;
          const el = keyEls.get(code);
          press(el);
          setTimeout(() => release(el), 120);
        }, i * 170);
      });
    }, 1100);
  }

  // ---- copy button ----
  document.querySelectorAll("[data-copy]").forEach((button) => {
    button.addEventListener("click", async () => {
      const text = document.getElementById(button.dataset.copy).textContent;
      try {
        await navigator.clipboard.writeText(text);
        button.textContent = "Copied";
      } catch {
        button.textContent = "Press ⌘C";
      }
      setTimeout(() => { button.textContent = "Copy"; }, 1600);
    });
  });
})();
