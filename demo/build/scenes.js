// Scènes de la vidéo. Chaque scène : build() crée les éléments, render(t, els) les place à l'instant t (secondes).
const SHOT = (n) => `shots/${n}.png`;
const L = .15; // la voix off commence 0,15 s après le début de la scène
const PHONE_Y = 1190, PHONE_S = 0.9;

function caption(text, y = 250, cls = '') {
  const c = $(`<div class="caption ${cls}">${text}</div>`);
  c.style.top = y + 'px';
  stage.appendChild(c);
  return c;
}
function show(el, t, t0, t1 = 1e9, { dy = 40, dur = .45 } = {}) {
  const a = p(t, t0, t0 + dur), b = p(t, t1, t1 + .3);
  el.style.opacity = a * (1 - b);
  el.style.transform = `translateY(${(1 - a) * dy - b * 20}px)`;
}
function creamBg() {
  bg('#FFF7EA', [[120, 260, 520, '#FFD8A8', .5], [980, 640, 460, '#CDEFD9', .6], [160, 1620, 560, '#FFD1D8', .45], [960, 1780, 420, '#FFE9B8', .6]]);
}
function phoneEl(shot) { const ph = phone(SHOT(shot)); stage.appendChild(ph); return ph; }
// Entrée du téléphone par le bas, puis léger mouvement continu.
function phoneIn(ph, t, t0 = 0, { x = 540, y = PHONE_Y, s = PHONE_S, r = 0 } = {}) {
  const k = p(t, t0, t0 + .7, E.out);
  place(ph, { x, y: y + (1 - k) * 900 + Math.sin(t * 1.3) * 6, s: s * (0.96 + .04 * k), r: r * k, o: k ? 1 : 0, w: 640, h: 1345 });
}
function crossShots(ph, t, list) { // list : [[t0, nom], ...]
  let cur = list[0][1];
  for (const [t0, n] of list) if (t >= t0) cur = n;
  setImg(ph, SHOT(cur));
}

SCENES.s1 = {
  build() {
    bg('#FF3D5A', [[200, 300, 700, '#FF6B81', .6], [900, 1700, 800, '#E02848', .55]]);
    const q = $(`<div class="abs" style="font:700 900px Readex;color:#F5B83D;opacity:.9;line-height:1">؟</div>`);
    stage.appendChild(q);
    const l1 = caption('قدّاش من مرّة<br>مشيت للحانوت…', 610);
    const l2 = caption('ورجعت<br>ناسي حاجة؟', 1000);
    for (const c of [l1, l2]) c.style.color = '#fff';
    l1.style.fontSize = '92px'; l2.style.fontSize = '132px';
    return { q, l1, l2 };
  },
  render(t, { q, l1, l2 }) {
    show(l1, t, .15);
    const k = p(t, L + 3.05, L + 3.6, E.back);
    l2.style.opacity = clamp((t - L - 3.05) / .2);
    l2.style.transform = `scale(${.6 + .4 * k}) rotate(${(1 - k) * -6}deg)`;
    const kq = p(t, L + 3.2, L + 4.0, E.back);
    place(q, { x: 270, y: 1560, s: (.4 + .6 * kq) * .55, r: Math.sin(t * 3) * 8, o: .9 * clamp((t - L - 3.2) / .3), w: q.offsetWidth, h: q.offsetHeight });
  },
};

SCENES.s2 = {
  build() {
    creamBg();
    const ring = $(`<svg class="abs" width="260" height="260" viewBox="0 0 24 24"><path fill="#16201B" d="M6.6 10.8c1.4 2.8 3.8 5.1 6.6 6.6l2.2-2.2c.3-.3.7-.4 1-.2 1.1.4 2.3.6 3.6.6.6 0 1 .4 1 1V20c0 .6-.4 1-1 1C10.6 21 3 13.4 3 4c0-.6.4-1 1-1h3.5c.6 0 1 .4 1 1 0 1.3.2 2.5.6 3.6.1.3 0 .7-.2 1L6.6 10.8z"/></svg>`);
    stage.appendChild(ring);
    const waves = [0, 1, 2].map(() => { const w = $(`<div class="ring" style="border-color:#FF3D5A"></div>`); stage.appendChild(w); return w; });
    const b1 = $(`<div class="bubble" style="background:#fff">نص كيلو ولا كيلو؟</div>`);
    const b2 = $(`<div class="bubble" style="background:#F5B83D;direction:rtl">Délice ولا Vitalait؟</div>`);
    const b3 = $(`<div class="bubble" style="background:#16201B;color:#fff;font-size:58px">آلو؟ تسمع فيّ؟</div>`);
    for (const b of [b1, b2, b3]) stage.appendChild(b);
    return { ring, waves, b1, b2, b3 };
  },
  render(t, { ring, waves, b1, b2, b3 }) {
    place(ring, { x: 540, y: 470, r: Math.sin(t * 40) * 9 * (t % 1.2 < .6 ? 1 : .1), w: 260, h: 260 });
    waves.forEach((w, i) => {
      const k = ((t + i * .4) % 1.2) / 1.2;
      Object.assign(w.style, { width: '300px', height: '300px', left: '390px', top: '320px', opacity: (1 - k) * .7, transform: `scale(${.8 + k * .9})` });
    });
    const pop = (el, t0, x, y, r) => {
      const k = p(t, t0, t0 + .5, E.back);
      place(el, { x, y, s: .3 + .7 * k, r: r * k, o: clamp((t - t0) / .15) });
    };
    pop(b3, .3, 520, 860, -2);
    pop(b1, L + 3.25, 540, 1130, -3);
    pop(b2, L + 5.25, 560, 1400, 2.5);
  },
};

SCENES.s3 = {
  build() {
    bg('#17A061', [[150, 300, 700, '#3CC184', .6], [980, 1600, 700, '#0E7A49', .6]]);
    const logo = $(`<img class="abs" src="brand/logo.png" style="width:520px;height:520px">`);
    const tag = caption('ليستة الدار،<br>في تليفونكم الزوز', 1020);
    tag.style.color = '#fff'; tag.style.fontSize = '80px';
    stage.appendChild(logo);
    const name = caption('القضية', 1010); name.style.color = '#fff'; name.style.fontSize = '150px';
    return { logo, tag, name };
  },
  render(t, { logo, tag, name }) {
    const k = p(t, .05, .75, E.back);
    place(logo, { x: 540, y: 640 + Math.sin(t * 2) * 8, s: .2 + .8 * k, r: (1 - k) * -12, w: 520, h: 520 });
    show(name, t, L + .45, L + 1.6);
    tag.style.top = '1060px';
    show(tag, t, L + 1.65);
  },
};

SCENES.s4 = {
  build() {
    creamBg();
    const c1 = caption('قول <span class="hl" style="background:#17A061">بصوتك</span>…', 170);
    const c2 = caption('والقضية تكتب<br><span class="hl" style="background:#FF3D5A">وحدها</span>', 140);
    const ph = phoneEl('03a_micro');
    const rings = [0, 1, 2].map(() => { const r = $(`<div class="ring" style="border-color:#FF3D5A;border-width:8px"></div>`); stage.appendChild(r); return r; });
    return { c1, c2, ph, rings };
  },
  render(t, { c1, c2, ph, rings }) {
    show(c1, t, .1, L + 6.1);
    show(c2, t, L + 6.2);
    phoneIn(ph, t, 0);
    crossShots(ph, t, [[0, '03a_micro'], [L + 1.6, '03b_ecoute'], [L + 6.15, '03c_articles']]);
    // Ondes autour du bouton pendant l'écoute.
    const on = t >= L + 1.6 && t < L + 6.15;
    rings.forEach((r, i) => {
      const k = ((t + i * .35) % 1.05) / 1.05;
      const cx = 540, cy = PHONE_Y - 1345 * PHONE_S / 2 + (18 + 1309 * 1449 / 2340) * PHONE_S;
      Object.assign(r.style, { width: '200px', height: '200px', left: (cx - 100) + 'px', top: (cy - 100) + 'px',
        opacity: on ? (1 - k) * .8 : 0, transform: `scale(${1 + k * 1.2})` });
    });
    // Zoom doux sur les articles reconnus.
    const z = p(t, L + 6.5, L + 7.8, E.inOut);
    zoomScreen(ph, 1 + .16 * z, .5, .06);
  },
};

SCENES.s5 = {
  build() {
    creamBg();
    const c = caption('اللي يزيد حاجة…<br>الآخر <span class="hl" style="background:#17A061">يشوفها في اللحظة</span>', 150);
    c.style.fontSize = '70px';
    const left = phoneEl('02_liste');
    const right = phoneEl('02_liste');
    const chip = $(`<div class="chip abs" style="background:#FF3D5A;color:#fff">+ طماطم</div>`);
    stage.appendChild(chip);
    const dots = [0, 1, 2, 3, 4].map(() => { const d = $(`<div class="abs" style="width:22px;height:22px;border-radius:50%;background:#17A061"></div>`); stage.appendChild(d); return d; });
    return { c, left, right, chip, dots };
  },
  render(t, { c, left, right, chip, dots }) {
    show(c, t, .1);
    phoneIn(left, t, 0, { x: 300, y: 1230, s: .66, r: -5 });
    phoneIn(right, t, .15, { x: 790, y: 1260, s: .66, r: 5 });
    const k = p(t, L + 1.4, L + 2.8, E.inOut);
    const x = lerp(300, 790, k), y = lerp(980, 1020, k) - Math.sin(k * Math.PI) * 260;
    place(chip, { x, y, s: .9 + .2 * Math.sin(k * Math.PI), o: clamp((t - L - 1.3) / .15) * (1 - p(t, L + 2.8, L + 3.1)) });
    dots.forEach((d, i) => {
      const kk = ((t * .9 + i * .2) % 1);
      place(d, { x: lerp(430, 660, kk), y: 1250 - Math.sin(kk * Math.PI) * 120, o: t > .8 ? .8 * Math.sin(kk * Math.PI) : 0, w: 22, h: 22 });
    });
    // Le téléphone de droite « reçoit » : petit rebond.
    const bump = p(t, L + 2.75, L + 2.95) * (1 - p(t, L + 2.95, L + 3.3));
    right.style.transform += ` scale(${1 + .05 * bump})`;
  },
};

SCENES.s6 = {
  build() {
    creamBg();
    const c1 = caption('في الحانوت،<br><span class="hl" style="background:#16201B">سكاني الكود</span>', 150);
    const c2 = caption('أخضر؟<br><span class="hl" style="background:#17A061">هي بيدها</span>', 150);
    const c3 = caption('برتقالي؟ نفس الماركة،<br><span class="hl" style="background:#F5B83D;color:#16201B">أما موش نفس الحجم</span>', 150);
    c3.style.fontSize = '66px';
    const ph = phoneEl('04a_courses');
    const flash = $(`<div class="abs" style="inset:0;background:#fff;opacity:0"></div>`);
    stage.appendChild(flash);
    return { c1, c2, c3, ph, flash };
  },
  render(t, { c1, c2, c3, ph, flash }) {
    const G = L + 1.75, O = L + 3.1;
    show(c1, t, .1, G - .1);
    show(c2, t, G, O - .1);
    show(c3, t, O);
    phoneIn(ph, t, 0);
    crossShots(ph, t, [[0, '04a_courses'], [G, '04b_scan_vert'], [O, '04c_scan_orange']]);
    flash.style.opacity = .55 * (1 - p(t, G, G + .25)) * (t >= G ? 1 : 0) + .55 * (1 - p(t, O, O + .25)) * (t >= O ? 1 : 0);
    const pulse = (t0) => t >= t0 ? Math.sin(clamp((t - t0) / .35) * Math.PI) : 0;
    ph.style.transform += ` scale(${1 + .03 * (pulse(G) + pulse(O))})`;
    zoomScreen(ph, 1 + .14 * p(t, O + 1.2, O + 2.6, E.inOut), .5, .55);
  },
};

SCENES.s7 = {
  build() {
    creamBg();
    const c1 = caption('ما لقيتهاش؟<br><span class="hl" style="background:#F5B83D;color:#16201B">ابعث اقتراح</span>', 150);
    const c2 = caption('والآخر يقبل ولا يرفض<br><span class="hl" style="background:#17A061">في ثانية</span>', 150);
    c2.style.fontSize = '68px';
    const ph = phoneEl('05a_attente');
    return { c1, c2, ph };
  },
  render(t, { c1, c2, ph }) {
    show(c1, t, .1, L + 3.85);
    show(c2, t, L + 3.95);
    phoneIn(ph, t, 0);
    crossShots(ph, t, [[0, '05a_attente'], [L + 3.95, '05b_remplacement']]);
    const z = p(t, L + 4.9, L + 6.1, E.inOut);
    zoomScreen(ph, 1 + .15 * z, .5, .85);
  },
};

SCENES.s8 = {
  build() {
    creamBg();
    const c1 = caption('<span class="hl" style="background:#17A061">علّم</span> اللي تشريتو', 170);
    const c2 = caption('بالتونسي، بالفرنسي<br>ولا بالأنقليزي', 150);
    c2.style.fontSize = '70px';
    const ph = phoneEl('02_liste');
    const chips = $(`<div class="abs" style="left:0;right:0;text-align:center;direction:ltr">
      <span class="chip" style="background:#FF3D5A;color:#fff">تونسي</span><span class="chip" style="background:#fff">Français</span><span class="chip" style="background:#fff">English</span></div>`);
    stage.appendChild(chips);
    return { c1, c2, ph, chips };
  },
  render(t, { c1, c2, ph, chips }) {
    show(c1, t, .1, L + 1.8);
    show(c2, t, L + 1.9);
    phoneIn(ph, t, 0, { y: 1150, s: .82 });
    crossShots(ph, t, [[0, '02_liste'], [L + 4.1, '06_francais'], [L + 5.1, '07_anglais']]);
    const z = p(t, .4, 1.4, E.inOut) * (1 - p(t, L + 3.7, L + 4.05));
    zoomScreen(ph, 1 + .22 * z, .5, .12);
    chips.style.top = '1735px';
    const k = p(t, L + 2.2, L + 2.7, E.back);
    chips.style.opacity = clamp((t - L - 2.2) / .2);
    chips.style.transform = `scale(${.6 + .4 * k})`;
    const sel = t < L + 4.1 ? 0 : t < L + 5.1 ? 1 : 2;
    [...chips.children].forEach((ch, i) => {
      const on = i === sel;
      ch.style.background = on ? '#FF3D5A' : '#fff';
      ch.style.color = on ? '#fff' : '#16201B';
    });
  },
};

SCENES.s9 = {
  build() {
    bg('#FF3D5A', [[200, 300, 700, '#FF6B81', .6], [900, 1700, 800, '#E02848', .55]]);
    const card = $(`<div class="abs" style="width:620px;height:620px;border-radius:140px;background:#fff;box-shadow:0 40px 90px rgba(0,0,0,.22)"></div>`);
    const logo = $(`<img class="abs" src="brand/logo.png" style="width:560px;height:560px">`);
    const name = caption('القضية', 1040); name.style.color = '#fff'; name.style.fontSize = '150px';
    const tag = caption('قضيتكم بالزوز، بلا صداع', 1250); tag.style.color = '#fff'; tag.style.fontSize = '68px'; tag.style.fontWeight = 600;
    const btn = $(`<div class="abs" style="padding:34px 80px;border-radius:999px;background:#16201B;color:#fff;font:700 72px Readex;white-space:nowrap">نزّلوها توّا</div>`);
    const small = caption('تونسي · Français · English', 1690); small.style.color = '#fff'; small.style.fontSize = '44px'; small.style.fontWeight = 500; small.style.direction = 'ltr';
    stage.appendChild(card); stage.appendChild(logo); stage.appendChild(btn);
    return { card, logo, name, tag, btn, small };
  },
  render(t, { card, logo, name, tag, btn, small }) {
    const k = p(t, .05, .7, E.back);
    place(card, { x: 540, y: 600, s: .3 + .7 * k, r: (1 - k) * 8, o: clamp(t / .15), w: 620, h: 620 });
    place(logo, { x: 540, y: 600 + Math.sin(t * 2.2) * 8, s: .3 + .7 * k, r: (1 - k) * -10, o: clamp(t / .15), w: 560, h: 560 });
    show(name, t, .35);
    show(tag, t, L + 1.35);
    const kb = p(t, L + 4.2, L + 4.7, E.back);
    place(btn, { x: 540, y: 1500, s: (.5 + .5 * kb) * (1 + .04 * Math.sin(Math.max(0, t - L - 4.7) * 6)), o: clamp((t - L - 4.2) / .2) });
    show(small, t, L + 4.6);
  },
};
