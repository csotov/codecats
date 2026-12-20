import React, {useLayoutEffect, useRef} from 'react';
import {AbsoluteFill, Composition, registerRoot, useCurrentFrame, spring} from 'remotion';
import * as T from 'three';
import {ball, group, kitten} from './models';

// "Los gatitos de Fibonacci" — explainer for w5l6, in two cuts:
// `Fibonacci` (horizontal 1280x720) and `FibonacciV` (vertical 720x1280).
// A 3D kitten colony (three.js) grows month by month while the DOM
// overlay carries the teaching: counts, the formula, the recursion
// tree with repeated calls in red, the TLE stamp and the fast tape.

const fps = 30;
// Set from the composition's props before anything renders.
let V = false;
const W = () => V ? 720 : 1280, H = () => V ? 1280 : 720;
const clamp = (t) => Math.max(0, Math.min(1, t));
const ease = (t) => (t = clamp(t)) * t * (3 - 2 * t);
const sin = Math.sin;

// Narration timing (seconds): where each line starts and how long it is
// spoken, measured on the single continuous voice take (narracion.wav).
const LINES = [[0.30, 5.70], [7.45, 5.62], [13.57, 8.20], [22.69, 12.45],
  [36.57, 8.30], [45.81, 6.87], [53.53, 6.13], [61.11, 7.55], [69.81, 8.00],
  [78.89, 5.69], [85.23, 9.43], [95.71, 7.77], [104.77, 4.39]]
  .map(([at, dur]) => ({at, dur}));
const END = LINES[12].at + LINES[12].dur + 1.2;
// A moment inside line i, as a fraction of how long that line is spoken.
const inLine = (i, frac) => LINES[i].at + frac * LINES[i].dur;
const at = (i) => LINES[i].at * fps;

// ------- 3D colony backdrop -------
function sky() {
  const cw = V ? 360 : 640, ch = V ? 640 : 360;
  const c = document.createElement('canvas'); c.width = cw; c.height = ch;
  const ctx = c.getContext('2d');
  const g = ctx.createLinearGradient(0, 0, 0, ch);
  g.addColorStop(0, '#101a3f'); g.addColorStop(.55, '#2a4a6e'); g.addColorStop(1, '#7fb2a5');
  ctx.fillStyle = g; ctx.fillRect(0, 0, cw, ch);
  const seed = (i) => ((sin(i * 143.3 + 92.4) * 7854.3) % 1 + 1) % 1;
  for (let i = 0; i < 150; i++) {
    const x = seed(i) * cw, y = seed(i + 150) * ch * .56;
    ctx.fillStyle = `rgba(243,238,207,${.3 + seed(i + 20) * .65})`;
    ctx.beginPath(); ctx.arc(x, y, .4 + seed(i + 92) * 1.5, 0, Math.PI * 2); ctx.fill();
  }
  ctx.fillStyle = '#fff2cf'; ctx.beginPath();
  ctx.arc(V ? 290 : 104, V ? 70 : 56, 22, 0, Math.PI * 2); ctx.fill();
  const tex = new T.CanvasTexture(c); tex.colorSpace = T.SRGBColorSpace; return tex;
}

// Month pop moments (seconds) for colony sizes 1,1,2,3,5,8,13.
// A month's kittens appear together, staggered by a few frames.
// Each month's kittens pop in on the word that names it.
const POPS = [15.35, 17.53, 25.35, 26.33, 27.39, 28.45, 29.35];
const MONTH_COUNTS = [1, 1, 2, 3, 5, 8, 13];
function monthCount(t) {
  let m = 0;
  for (let i = 0; i < 7; i++) if (t >= POPS[i]) m = i;
  return {month: m + 1, count: t >= POPS[m] ? MONTH_COUNTS[m] : 0};
}

// 13 meadow slots, centered. Horizontal: two staggered rows of 7 and 6.
// Vertical: four narrower rows (3, 4, 3, 3) going back into the meadow.
function slots() {
  const rows = V ? [3, 4, 3, 3] : [7, 6];
  const out = [];
  rows.forEach((n, r) => {
    for (let k = 0; k < n; k++) {
      if (V) out.push([(k - (n - 1) / 2) * 1.25 + (r % 2 && n === 3 ? .3 : 0), -.6 - r * 1.35]);
      else out.push([(k - (n - 1) / 2) * 1.5 + (r ? .75 : 0), r ? -2.6 : -1.1]);
    }
  });
  return out;
}

function makeScene(canvas) {
  const SLOTS = slots();
  const rw = V ? 360 : 640, rh = V ? 640 : 360;
  const renderer = new T.WebGLRenderer({canvas, antialias: true, preserveDrawingBuffer: true});
  renderer.setSize(rw, rh, false); renderer.outputColorSpace = T.SRGBColorSpace;
  const scene = new T.Scene(); scene.background = sky();
  scene.fog = new T.FogExp2('#9cc5cc', .040);
  const camera = new T.PerspectiveCamera(V ? 52 : 34, rw / rh, .1, 100);
  scene.add(new T.HemisphereLight('#fff1de', '#a7bace', 1.6));
  for (const [x, y, z, c, it] of [[-4, 7, 5, '#ffddab', 2.2], [4, 3, -4, '#9ee7ff', 1.9]]) {
    const l = new T.DirectionalLight(c, it); l.position.set(x, y, z); scene.add(l);
  }
  const world = group(scene);
  ball(world, '#b8d4c8', 0, -.9, -1, 13, .8, 7);
  const cats = [];
  for (let i = 0; i < 13; i++) {
    const cat = kitten(world, i % 3);
    const [x, z] = SLOTS[i];
    cat.g.position.set(x, -.05, z);
    cat.g.rotation.y = -.2 + .4 * ((i * 37 % 10) / 10);
    cat.g.scale.setScalar(baseScale(i));
    cat.g.visible = false;
    cats.push(cat);
  }
  function baseScale(i) { return V ? .66 - .03 * Math.floor(-(SLOTS[i][1] + .6) / 1.35) : i < 7 ? .62 : .55; }

  const popAt = [];
  let prev = 0;
  for (let m = 0; m < 7; m++) {
    const cnt = MONTH_COUNTS[m];
    for (let i = prev; i < cnt; i++) popAt[i] = POPS[m] + (i - prev) * .18;
    prev = cnt;
  }

  return {
    draw(f) {
      const t = f / fps;
      // Static backdrop during the infographic scenes: the canvas keeps
      // its last painted frame (preserveDrawingBuffer).
      const calm = t > LINES[4].at - .3 && t < LINES[11].at + 1.2;
      if (calm && f > at(4)) return;
      if (V) {
        camera.position.set(.1 * sin(t * .21), 3.6 + .06 * sin(t * .33), 8.4);
        camera.lookAt(0, .9, -2.4);
      } else {
        camera.position.set(.1 * sin(t * .21), 3.05 + .06 * sin(t * .33), 8.6);
        camera.lookAt(0, 1.05, -1.6);
      }
      for (let i = 0; i < 13; i++) {
        const cat = cats[i];
        const pop = popAt[i] === undefined ? Infinity : popAt[i];
        if (t < pop) { cat.g.visible = false; continue; }
        cat.g.visible = true;
        const s = ease((t - pop) / .5);
        const base = baseScale(i);
        cat.g.scale.setScalar(base * (0.2 + 0.8 * s));
        const [x, z] = SLOTS[i];
        const bounce = .10 * Math.abs(sin((t - pop) * 6)) * (1 - s)
          + (t > LINES[12].at ? .06 * Math.abs(sin(t * 5 + i)) : 0);
        cat.g.position.set(x, -.05 + bounce, z);
        cat.head.rotation.z = .10 * sin(t * 2.2 + i * 1.7);
        cat.tail.rotation.y = .26 * sin(t * 3.6 + i);
        for (const eye of cat.eyes)
          eye.scale.y = 1 - .93 * Math.pow(Math.max(0, Math.cos((t - .6 + i * .13) * 2.6)), 68);
      }
      renderer.render(scene, camera);
    },
    dispose() { scene.background.dispose(); scene.traverse(o => o.geometry?.dispose()); renderer.dispose(); }
  };
}

// ------- DOM overlay -------
const MONO = '"JetBrains Mono", monospace';
const panelIn = (f, start, dur = 14) =>
  spring({frame: f - start, fps, config: {damping: 16, stiffness: 180}, durationInFrames: dur});

function Chip({children, color = '#ffd86b', size = 30, mono = false, extra}) {
  return <div style={{
    display: 'inline-block', padding: '10px 22px', borderRadius: 18,
    background: 'rgba(11,16,38,.86)', border: `3px solid ${color}`,
    color, fontSize: size, fontWeight: 800,
    fontFamily: mono ? MONO : 'system-ui, sans-serif',
    boxShadow: '0 6px 24px rgba(0,0,0,.35)', maxWidth: V ? 640 : undefined,
    lineHeight: 1.25, ...extra,
  }}>{children}</div>;
}

function TitleCard({f}) {
  const s = panelIn(f, 6);
  const out = 1 - ease((f - (LINES[0].dur * fps - 14)) / 14);
  if (f > at(1) - 4) return null;
  return <div style={{position: 'absolute', inset: 0, display: 'flex', flexDirection: 'column',
      alignItems: 'center', justifyContent: V ? 'flex-start' : 'center', paddingTop: V ? 250 : 0,
      opacity: Math.min(s, out),
      transform: `scale(${.6 + .4 * s})`}}>
    <div style={{fontSize: V ? 80 : 84, fontWeight: 900, color: '#fff6ff', textAlign: 'center',
        textShadow: '0 6px 0 #4a2f6e, 0 12px 32px rgba(0,0,0,.5)', lineHeight: 1.08}}>
      Los gatitos de<br/><span style={{color: '#ffd86b'}}>Fibonacci</span>
    </div>
    <div style={{marginTop: 26}}><Chip color="#4dc8ff" size={28}>una idea, paso a paso</Chip></div>
  </div>;
}

function MonthHud({f}) {
  const t = f / fps;
  if (t < LINES[2].at - .43 || t > LINES[4].at - .4) return null;
  const {month, count} = monthCount(t);
  const sums = [[1, 1, 2], [1, 2, 3], [2, 3, 5], [3, 5, 8], [5, 8, 13]];
  const si = month - 3;
  return <>
    <div style={{position: 'absolute', top: V ? 60 : 24, left: 30}}>
      <Chip color="#b6ff3d" size={34}>Mes {month}</Chip>
    </div>
    <div style={{position: 'absolute', top: V ? 50 : 20, right: 30, textAlign: 'center'}}>
      <div style={{fontSize: 96, fontWeight: 900, color: '#fff6ff',
          textShadow: '0 5px 0 #4a2f6e, 0 10px 26px rgba(0,0,0,.5)'}}>{count}</div>
      <div style={{fontSize: 26, fontWeight: 800, color: '#ffd86b'}}>gatitos</div>
    </div>
    {si >= 0 && si < sums.length && t > inLine(2, .915) ? (
      <div style={{position: 'absolute', bottom: V ? 150 : 26, left: 0, right: 0, textAlign: 'center'}}>
        <Chip mono size={40}>{sums[si][0]} + {sums[si][1]} = {sums[si][2]}</Chip>
      </div>) : null}
  </>;
}

function FormulaCard({f}) {
  if (f < at(4) || f > at(6)) return null;
  const s = panelIn(f, at(4));
  return <div style={{position: 'absolute', inset: 0, display: 'flex', alignItems: 'center',
      justifyContent: 'center', opacity: s, transform: `translateY(${(1 - s) * 40}px)`}}>
    <div style={{background: 'rgba(11,16,38,.92)', borderRadius: 28, padding: V ? '40px 36px' : '34px 56px',
        border: '4px solid #ffd86b', boxShadow: '0 18px 60px rgba(0,0,0,.5)', textAlign: 'center',
        maxWidth: V ? 640 : undefined}}>
      {V ? <div style={{fontFamily: MONO, fontSize: 66, fontWeight: 800, color: '#fff6ff', lineHeight: 1.35}}>
        f(n) <span style={{color: '#8f9bb3'}}>=</span><br/>
        <span style={{color: '#4dc8ff'}}>f(n-1)</span><br/>
        <span style={{color: '#8f9bb3'}}>+</span>{' '}
        <span style={{color: '#ff6b9a'}}>f(n-2)</span>
      </div> : <div style={{fontFamily: MONO, fontSize: 64, fontWeight: 800, color: '#fff6ff'}}>
        f(n) <span style={{color: '#8f9bb3'}}>=</span>{' '}
        <span style={{color: '#4dc8ff'}}>f(n-1)</span>{' '}
        <span style={{color: '#8f9bb3'}}>+</span>{' '}
        <span style={{color: '#ff6b9a'}}>f(n-2)</span>
      </div>}
      <div style={{marginTop: 18, fontSize: 30, fontWeight: 700, color: '#ffd86b'}}>
        cada mes = la suma de los dos anteriores
      </div>
    </div>
  </div>;
}

// Recursion tree: the real f(n) calls, 13 nodes.
const TREE = [
  ['5', 'f(5)', 0.0, 0, null],
  ['4', 'f(4)', -330, 108, '5'],
  ['3a', 'f(3)', 330, 108, '5'],
  ['3b', 'f(3)', -520, 216, '4'],
  ['2a', 'f(2)', -150, 216, '4'],
  ['2b', 'f(2)', 200, 216, '3a'],
  ['1a', 'f(1)', 470, 216, '3a'],
  ['2c', 'f(2)', -600, 324, '3b'],
  ['1b', 'f(1)', -430, 324, '3b'],
  ['1c', 'f(1)', -250, 324, '2a'],
  ['0a', 'f(0)', -60, 324, '2a'],
  ['1d', 'f(1)', 140, 324, '2b'],
  ['0b', 'f(0)', 340, 324, '2b'],
];
const RED = new Set(['3b', '2a', '2b', '2c']);
// Vertical cut: same tree, narrower and taller (leaves 110 apart).
const TREE_V = {
  '5': [56, 0], '4': [-135, 200], '3a': [247, 200],
  '3b': [-245, 400], '2a': [-25, 400], '2b': [195, 400], '1a': [300, 400],
  '2c': [-300, 600], '1b': [-190, 600], '1c': [-80, 600], '0a': [30, 600],
  '1d': [140, 600], '0b': [250, 600],
};
const treeXY = (n) => V ? TREE_V[n[0]] : [n[2], n[3] + 118];

function TreePanel({f}) {
  if (f < at(5) + 10 || f > at(8) + 6) return null;
  const s = panelIn(f, at(5) + 10);
  const redOn = f >= at(7) + 8;
  const grown = (i) => ease(clamp((f - (at(5) + 16 + i * 5)) / 12));
  return <div style={{position: 'absolute', inset: 0, opacity: s}}>
    <div style={{position: 'absolute', inset: 0, background: 'rgba(11,16,38,.88)'}}/>
    <div style={{position: 'absolute', top: V ? 90 : 26, left: 0, right: 0, textAlign: 'center'}}>
      <Chip color="#4dc8ff" size={V ? 30 : 32} mono>recursión: cada llamada abre dos más</Chip>
    </div>
    <svg viewBox={V ? '-360 -360 720 1280' : '-680 60 1360 430'}
        style={{position: 'absolute', inset: 0, width: '100%', height: '100%'}}>
      {TREE.map((n) => {
        const [id, , , , p] = n;
        if (!p) return null;
        const parent = TREE.find(m => m[0] === p);
        const g = grown(TREE.findIndex(m => m[0] === id));
        if (g <= 0) return null;
        const [x1, y1] = treeXY(parent), [x2, y2] = treeXY(n);
        return <line key={'e' + id} x1={x1} y1={y1} x2={x2} y2={y2}
          stroke={redOn && RED.has(id) ? '#ff5d5d' : '#8f9bb3'} strokeWidth={5} opacity={g}/>;
      })}
      {TREE.map((n, i) => {
        const [id, label] = n;
        const g = grown(i);
        if (g <= 0) return null;
        const red = redOn && RED.has(id);
        const pulse = red ? 1 + .12 * sin(f * .35) : 1;
        const [x, y] = treeXY(n), bw = V ? 96 : 128;
        return <g key={id} transform={`translate(${x} ${y}) scale(${g * pulse})`} opacity={g}>
          <rect x={-bw / 2} y={-34} width={bw} height={68} rx={18}
            fill={red ? '#3a1420' : '#1c2a52'} stroke={red ? '#ff5d5d' : '#4dc8ff'} strokeWidth={5}/>
          <text x={0} y={11} textAnchor="middle" fontSize={V ? 30 : 34} fontWeight={800}
            fill={red ? '#ff8f8f' : '#fff6ff'} fontFamily={MONO}>{label}</text>
        </g>;
      })}
    </svg>
    {redOn && <div style={{position: 'absolute', bottom: V ? 140 : 20, left: 0, right: 0, textAlign: 'center'}}>
      <Chip color="#ff5d5d" size={30}>los rojos se repiten: mismo cálculo, otra vez</Chip>
    </div>}
  </div>;
}

function TlePanel({f}) {
  if (f < at(8) + 6 || f > at(9)) return null;
  const t = (f - at(8) - 6) / fps;
  // Llamadas reales de la recursión directa con casos base f(0), f(1):
  // C(n) = C(n-1) + C(n-2) + 1 = 2·fib(n+1) - 1; C(40) = 331.160.281.
  const calls = Math.round(Math.exp(Math.log(331160281) * clamp(t / 2.2)));
  const shake = t > 1.6 ? sin(f * 1.7) * 6 : 0;
  const stamp = ease((t - 2.5) / .5);
  return <div style={{position: 'absolute', inset: 0, transform: `translateX(${shake}px)`}}>
    <div style={{position: 'absolute', inset: 0, background: 'rgba(11,16,38,.88)'}}/>
    <div style={{position: 'absolute', inset: 0, display: 'flex', flexDirection: 'column',
        alignItems: 'center', justifyContent: 'center'}}>
      <div style={{fontSize: 30, fontWeight: 800, color: '#8f9bb3'}}>con n = 40, llamadas:</div>
      <div style={{fontFamily: MONO, fontSize: V ? 84 : 88, fontWeight: 900, color: '#ff6b9a',
          textShadow: '0 8px 30px rgba(0,0,0,.5)'}}>
        {calls.toLocaleString('es-ES').replace(/,/g, '.')}
      </div>
      {stamp > 0 && <div style={{marginTop: 30, opacity: stamp, transform: `scale(${2 - stamp}) rotate(-6deg)`}}>
        <div style={{padding: '16px 40px', border: '8px solid #ff5d5d', borderRadius: 16,
            color: '#ff5d5d', fontSize: 54, fontWeight: 900, letterSpacing: 2,
            background: 'rgba(58,20,32,.6)'}}>TIEMPO AGOTADO</div>
      </div>}
    </div>
  </div>;
}

function TapePanel({f}) {
  if (f < at(9) + 6 || f > at(11)) return null;
  const s = panelIn(f, at(9) + 6);
  const seq = [0, 1, 1, 2, 3, 5, 8, 13, 21];
  const t = (f - at(10)) / fps;
  // Every consecutive pair, so no sum is skipped: (0,1) with "cero y uno
  // suman uno", (1,1) with "uno y uno suman dos", (2,3) lights mid-phrase
  // of "dos y tres suman cinco", then the cascade of "un paso por cada
  // número".
  const TAPE_PAIRS = [[0, 1], [1, 2], [2, 3], [3, 4], [4, 5], [5, 6], [6, 7]];
  // Seconds into line 10 where each pair lights up, on the spoken sums.
  const TAPE_BEATS = [0.1, 3.02, 4.96, 6.10, 8.2, 8.76, 9.36];
  const steps = TAPE_BEATS.filter(b => t >= b).length;
  const pair = steps > 0 ? TAPE_PAIRS[steps - 1] : null;
  const lastBeat = steps > 0 ? TAPE_BEATS[steps - 1] : 0;
  const slide = ease((t - lastBeat) / .5);
  return <div style={{position: 'absolute', inset: 0, opacity: s}}>
    <div style={{position: 'absolute', inset: 0, background: 'rgba(11,16,38,.88)'}}/>
    <div style={{position: 'absolute', top: V ? 70 : 40, left: 0, right: 0, textAlign: 'center'}}>
      <Chip color="#b6ff3d" size={V ? 30 : 32} mono>la cinta: solo los últimos dos números</Chip>
    </div>
    <div style={{position: 'absolute', top: V ? 230 : 280, left: 0, right: 0, display: 'flex',
        flexDirection: V ? 'column' : 'row', alignItems: 'center', justifyContent: 'center',
        gap: V ? 10 : 14}}>
      {seq.slice(0, 9).map((v, i) => {
        const active = pair !== null && (i === pair[0] || i === pair[1]);
        const done = pair !== null && i < pair[0];
        return <div key={i} style={{
          width: V ? 220 : 96, height: V ? 82 : 96, borderRadius: 20, display: 'flex', alignItems: 'center',
          justifyContent: 'center', fontFamily: MONO, fontSize: 44, fontWeight: 900,
          background: active ? '#2f4a8f' : done ? '#1c2a52' : '#131c3a',
          border: `4px solid ${active ? '#b6ff3d' : done ? '#4dc8ff' : '#38486e'}`,
          color: active ? '#eaffc9' : '#fff6ff',
          transform: V ? `translateX(${active ? 30 + 10 * (1 - slide) : 0}px)`
            : `translateY(${active ? -8 * (1 - slide) : 0}px)`,
        }}>{v}</div>;
      })}
    </div>
    <div style={{position: 'absolute', bottom: V ? 90 : 90, left: 0, right: 0, textAlign: 'center'}}>
      <Chip color="#4dc8ff" size={30}>
        {f < at(10) ? 'sumás el último par, escribís, avanzás' : `paso ${Math.max(1, steps)} · un paso por cada número`}
      </Chip>
    </div>
  </div>;
}

function SummaryPanel({f}) {
  if (f < at(11) || f > at(12) + 8) return null;
  const s = panelIn(f, at(11));
  const card = (title, sub, color, dx) => (
    <div style={{flex: 1, margin: V ? '18px 0' : '0 18px', background: 'rgba(28,42,82,.95)', borderRadius: 24,
        padding: '30px 26px', border: `4px solid ${color}`, textAlign: 'center'}}>
      <div style={{fontFamily: MONO, fontSize: 44, fontWeight: 900, color}}>{title}</div>
      <div style={{marginTop: 12, fontSize: 30, fontWeight: 700, color: '#fff6ff'}}>{sub}</div>
    </div>);
  return <div style={{position: 'absolute', inset: 0, opacity: s}}>
    <div style={{position: 'absolute', inset: 0, background: 'rgba(11,16,38,.88)'}}/>
    <div style={{position: 'absolute', top: V ? 260 : 170, left: V ? 60 : 90, right: V ? 60 : 90,
        display: 'flex', flexDirection: V ? 'column' : 'row'}}>
      {card('recursión', 'te ayuda a pensar la idea', '#ff6b9a')}
      {card('la cinta', 'la hace correr rapidísimo', '#b6ff3d')}
    </div>
    <div style={{position: 'absolute', bottom: V ? 260 : 120, left: 0, right: 0, textAlign: 'center'}}>
      <Chip color="#ffd86b" size={30}>pronto: programación dinámica junta las dos</Chip>
    </div>
  </div>;
}

function Signoff({f}) {
  if (f < at(12)) return null;
  const s = panelIn(f, at(12));
  return <div style={{position: 'absolute', top: V ? 130 : 60, left: V ? 30 : 0, right: V ? 30 : 0,
      textAlign: 'center', opacity: s, transform: `scale(${.7 + .3 * s})`}}>
    <div style={{fontSize: V ? 70 : 72, fontWeight: 900, color: '#fff6ff', lineHeight: 1.1,
        textShadow: '0 6px 0 #4a2f6e, 0 12px 30px rgba(0,0,0,.5)'}}>
      ¡Ahora te toca <span style={{color: '#ffd86b'}}>a vos</span>!
    </div>
    <div style={{marginTop: 18, fontSize: 34, fontWeight: 800, color: '#4dc8ff'}}>
      programá la colonia y hacé rugir a los michis
    </div>
  </div>;
}

function Film({vert}) {
  V = vert;
  const canvas = useRef(null), stage = useRef(null);
  const frame = useCurrentFrame();
  useLayoutEffect(() => { stage.current = makeScene(canvas.current); return () => stage.current.dispose(); }, []);
  useLayoutEffect(() => { stage.current.draw(frame); }, [frame]);
  return <AbsoluteFill style={{background: '#101a3f'}}>
    <canvas ref={canvas} style={{width: W(), height: H()}}/>
    <TitleCard f={frame}/>
    <MonthHud f={frame}/>
    <FormulaCard f={frame}/>
    <TreePanel f={frame}/>
    <TlePanel f={frame}/>
    <TapePanel f={frame}/>
    <SummaryPanel f={frame}/>
    <Signoff f={frame}/>
  </AbsoluteFill>;
}

registerRoot(() => <>
  <Composition id="Fibonacci" component={Film} defaultProps={{vert: false}}
    width={1280} height={720} fps={fps} durationInFrames={Math.ceil(END * fps)}/>
  <Composition id="FibonacciV" component={Film} defaultProps={{vert: true}}
    width={720} height={1280} fps={fps} durationInFrames={Math.ceil(END * fps)}/>
</>);
