// "El reparto del atún" — vertical explainer for w5l7 (Euclid's gcd).
import React from 'react';
import {Composition, registerRoot, useCurrentFrame} from 'remotion';
import {Meadow, fps, ease, clamp} from './scene';
import {Chip, Dim, TopChip, panelIn} from './dom';

// Narration timing (seconds), measured on the Orus take.
const LINES = [[0.3, 5.4], [6.5, 5.0], [12.36, 7.95], [20.82, 4.7],
  [25.62, 16.17], [42.22, 6.43], [49.28, 12.65], [62.64, 13.09],
  [76.1, 13.15], [90.2, 9.37], [100.68, 2.49]]
  .map(([at, dur]) => ({at, dur}));
const END = LINES[10].at + LINES[10].dur + 1.2;
const at = (i) => LINES[i].at * fps;
// Beats inside line 4 (the tape): row1 div, row1 rest, play-pair, row2 div,
// row2 rest, when-zero, answer.
const TAPE_BEATS = [28.78, 31.52, 32.66, 35.02, 36.9, 38.06, 41.24];
// Beats inside line 7 (the recursion chain): rule said, calls start, final.
const CHAIN_BEATS = [65.06, 70.06, 74.84];
const MONO = '"JetBrains Mono", monospace';
const ats = (sec) => sec * fps;
const sin = Math.sin;

function TitleCard({f}) {
  const s = panelIn(f, 6);
  const out = 1 - ease((f - (at(1) + LINES[1].dur * fps - 30)) / 20);
  if (out <= 0) return null;
  return <div style={{position: 'absolute', inset: 0, display: 'flex', flexDirection: 'column',
      alignItems: 'center', justifyContent: 'flex-start', paddingTop: 210,
      opacity: Math.min(s, out), transform: `scale(${.6 + .4 * s})`}}>
    <div style={{fontSize: 78, fontWeight: 900, color: '#fff6ff', textAlign: 'center',
        textShadow: '0 6px 0 #4a2f6e, 0 12px 32px rgba(0,0,0,.5)', lineHeight: 1.08}}>
      El reparto<br/><span style={{color: '#ffd86b'}}>del atún</span>
    </div>
    <div style={{marginTop: 24}}><Chip color="#4dc8ff" size={28}>un truco de hace 2300 años</Chip></div>
    <div style={{marginTop: 30, display: 'flex', gap: 18}}>
      <Chip mono size={30} color="#ff9d5c">48 latas</Chip>
      <Chip mono size={30} color="#4dc8ff">36 platos</Chip>
    </div>
  </div>;
}

// Two stacks of portions (crates vs plates) with the question chip.
function StacksPanel({f}) {
  if (f < at(1) + 100 || f > at(2) + 8) return null;
  const s = panelIn(f, at(1));
  const rows = 12;
  const appear = (i, off) => ease(clamp((f - (at(1) + 6 + off + i * 2)) / 10));
  const col = (n, color, label, off) => (
    <div style={{display: 'flex', flexDirection: 'column-reverse', alignItems: 'center', gap: 3}}>
      {Array.from({length: rows}).map((_, i) => {
        const on = i < Math.round(n / 4) * (12 / rows) || i * 4 < n;
        const lit = i < Math.ceil(n / 4);
        const g = lit ? appear(i, off) : 0;
        return <div key={i} style={{width: 120, height: 34, borderRadius: 8,
          background: lit ? color : 'transparent',
          border: lit ? '3px solid rgba(255,255,255,.25)' : 'none',
          opacity: g, transform: `scale(${.5 + .5 * g})`}}/>;
      })}
      <div style={{marginTop: 8, fontFamily: MONO, fontSize: 40, fontWeight: 900, color}}>{label}</div>
    </div>);
  return <div style={{position: 'absolute', inset: 0, opacity: s}}>
    <Dim/>
    <TopChip color="#ff9d5c">porciones iguales, lo más grandes posible</TopChip>
    <div style={{position: 'absolute', top: 240, left: 0, right: 0, display: 'flex',
        justifyContent: 'center', gap: 90}}>
      {col(48, '#ff9d5c', '48', 0)}
      {col(36, '#4dc8ff', '36', 20)}
    </div>
    <div style={{position: 'absolute', bottom: 200, left: 0, right: 0, textAlign: 'center'}}>
      <Chip size={30}>¿de cuánto es cada porción?</Chip>
    </div>
  </div>;
}

// 48 = 12×4 and 36 = 12×3 as dot grids, lighting with the voice.
function TwelvePanel({f}) {
  if (f < at(2) + 4 || f > at(3)) return null;
  const s = panelIn(f, at(2) + 4);
  const t = f / fps;
  const grid = (rows, cols, color, litAt, label, labelAt) => {
    const lit = t >= litAt;
    const llit = t >= labelAt;
    return <div style={{textAlign: 'center', opacity: s}}>
      <div style={{display: 'inline-grid', gridTemplateColumns: `repeat(${cols}, 22px)`,
          gap: 4, padding: 12, borderRadius: 16,
          border: `4px solid ${lit ? color : '#38486e'}`, background: 'rgba(28,42,82,.9)',
          transition: 'border-color .2s'}}>
        {Array.from({length: rows * cols}).map((_, i) =>
          <div key={i} style={{width: 22, height: 22, borderRadius: '50%',
            background: lit ? color : '#38486e'}}/>)}
      </div>
      <div style={{marginTop: 10, fontFamily: MONO, fontSize: 34, fontWeight: 900,
          color: llit ? '#fff6ff' : '#8f9bb3', opacity: llit ? 1 : .5}}>{label}</div>
    </div>;
  };
  const stamp = ease((t - 19.5) / .3);
  return <div style={{position: 'absolute', inset: 0}}>
    <Dim/>
    <TopChip color="#b6ff3d">el doce entra exacto en los dos</TopChip>
    <div style={{position: 'absolute', top: 230, left: 0, right: 0, display: 'flex',
        flexDirection: 'column', alignItems: 'center', gap: 26}}>
      {grid(4, 12, '#ff9d5c', 15.0, '48 = 4 × 12', 15.0)}
      {grid(3, 12, '#4dc8ff', 17.08, '36 = 3 × 12', 17.08)}
    </div>
    {stamp > 0 && <div style={{position: 'absolute', bottom: 240, left: 0, right: 0,
        textAlign: 'center', opacity: stamp, transform: `scale(${1.6 - .6 * stamp})`}}>
      <Chip color="#b6ff3d" size={36} mono>nada más grande entra</Chip>
    </div>}
  </div>;
}

// The division tape: each row appears when the voice says it.
function TapePanel({f}) {
  if (f < at(4) + 90 || f > at(5) + 4) return null;
  const s = panelIn(f, at(4));
  const t = f / fps;
  const rows = [
    {at: TAPE_BEATS[0], rest: TAPE_BEATS[1], a: 48, b: 36, q: 1, r: 12},
    {at: TAPE_BEATS[3], rest: TAPE_BEATS[4], a: 36, b: 12, q: 3, r: 0},
  ];
  const playBeat = ease((t - TAPE_BEATS[2]) / .3);
  const ans = ease((t - TAPE_BEATS[6]) / .35);
  const row = (spec, y) => {
    const g = ease((t - spec.at) / .35);
    if (g <= 0) return null;
    const restOn = t >= spec.rest;
    return <div key={y} style={{position: 'absolute', top: y, left: 0, right: 0,
        display: 'flex', justifyContent: 'center', opacity: g,
        transform: `translateY(${(1 - g) * 40}px)`}}>
      <div style={{display: 'flex', alignItems: 'center', gap: 14, padding: '16px 26px',
          borderRadius: 20, background: 'rgba(28,42,82,.95)',
          border: `4px solid ${restOn ? '#b6ff3d' : '#4dc8ff'}`}}>
        <span style={{fontFamily: MONO, fontSize: 46, fontWeight: 900, color: '#fff6ff'}}>
          {spec.a} ÷ {spec.b}</span>
        <span style={{fontFamily: MONO, fontSize: 40, color: '#8f9bb3'}}>= {spec.q}</span>
        <span style={{fontFamily: MONO, fontSize: 40, fontWeight: 900,
            color: restOn ? '#b6ff3d' : '#38486e'}}>
          {restOn ? (spec.r === 0 ? 'sobra 0' : `sobran ${spec.r}`) : 'sobra…'}</span>
      </div>
    </div>;
  };
  return <div style={{position: 'absolute', inset: 0, opacity: s}}>
    <Dim/>
    <TopChip color="#ffd86b" mono>dividí y quedate con el resto</TopChip>
    {row(rows[0], 260)}
    {playBeat > 0 && t < TAPE_BEATS[3] + 1.5 && (
      <div style={{position: 'absolute', top: 400, left: 0, right: 0, textAlign: 'center',
          opacity: playBeat}}>
        <Chip mono size={34} color="#4dc8ff">ahora jugás con 36 y 12</Chip>
      </div>)}
    {row(rows[1], 500)}
    {ans > 0 && <div style={{position: 'absolute', top: 680, left: 0, right: 0,
        textAlign: 'center', opacity: ans, transform: `scale(${1.7 - .7 * ans})`}}>
      <div style={{display: 'inline-block', padding: '20px 44px', borderRadius: 24,
          border: '6px solid #b6ff3d', background: 'rgba(28,42,82,.95)',
          fontFamily: MONO, fontSize: 72, fontWeight: 900, color: '#b6ff3d',
          boxShadow: '0 12px 40px rgba(0,0,0,.5)'}}>12</div>
      <div style={{marginTop: 14}}><Chip size={28}>cuando sobra cero, el que queda es la respuesta</Chip></div>
    </div>}
  </div>;
}

function EuclidPanel({f}) {
  if (f < at(5) || f > at(6) + 4) return null;
  const s = panelIn(f, at(5) + 4);
  return <div style={{position: 'absolute', inset: 0, opacity: s}}>
    <Dim/>
    <div style={{position: 'absolute', inset: 0, display: 'flex', flexDirection: 'column',
        alignItems: 'center', justifyContent: 'center', gap: 26}}>
      <div style={{fontSize: 44, fontWeight: 900, color: '#ffd86b',
          textShadow: '0 5px 0 #4a2f6e'}}>el algoritmo de Euclides</div>
      <div style={{fontFamily: MONO, fontSize: 58, fontWeight: 900, color: '#fff6ff',
          background: 'rgba(28,42,82,.95)', padding: '26px 40px', borderRadius: 24,
          border: '4px solid #4dc8ff', textAlign: 'center', lineHeight: 1.5}}>
        gcd(a, b)<br/>
        <span style={{color: '#4dc8ff'}}>= gcd(b, a mod b)</span>
      </div>
      <Chip size={30}>funciona siempre, con cualquier par</Chip>
    </div>
  </div>;
}

// Why it works: a common divisor also divides the rest.
function WhyPanel({f}) {
  if (f < at(6) + 3 * fps || f > at(7)) return null;
  const s = panelIn(f, at(6) + 6);
  const t = f / fps;
  const chain = ease((t - 53.7) / .4);
  const conserve = ease((t - 57.6) / .4);
  return <div style={{position: 'absolute', inset: 0, opacity: s}}>
    <Dim/>
    <TopChip color="#4dc8ff">¿por qué funciona?</TopChip>
    <div style={{position: 'absolute', top: 230, left: 0, right: 0, textAlign: 'center'}}>
      <Chip mono size={32}>lo que divide a los dos también divide al resto</Chip>
    </div>
    {chain > 0 && <div style={{position: 'absolute', top: 430, left: 0, right: 0,
        display: 'flex', justifyContent: 'center', gap: 12, opacity: chain}}>
      {['÷48 ✓', '÷36 ✓', '÷12 ✓'].map((x, i) =>
        <Chip key={i} mono size={30} color={i === 2 ? '#b6ff3d' : '#8f9bb3'}>{x}</Chip>)}
    </div>}
    <div style={{position: 'absolute', top: 570, left: 0, right: 0, textAlign: 'center'}}>
      <Chip mono size={30} color="#ffd86b">48 − 36 = 12, y 12 sigue en el juego</Chip>
    </div>
    {conserve > 0 && <div style={{position: 'absolute', top: 700, left: 0, right: 0,
        textAlign: 'center', opacity: conserve}}>
      <Chip size={30} color="#b6ff3d">la respuesta se conserva en cada paso</Chip>
    </div>}
  </div>;
}

// Recursion chain: gcd(48,36) → gcd(36,12) → gcd(12,0) → 12.
function ChainPanel({f}) {
  if (f < at(7) + 2 * fps || f > at(8)) return null;
  const s = panelIn(f, at(7) + 4);
  const t = f / fps;
  const nodes = [
    {label: 'gcd(48, 36)', at: CHAIN_BEATS[1]},
    {label: 'gcd(36, 12)', at: 71.8},
    {label: 'gcd(12, 0)', at: 73.44},
  ];
  const ans = ease((t - CHAIN_BEATS[2]) / .35);
  return <div style={{position: 'absolute', inset: 0, opacity: s}}>
    <Dim/>
    <TopChip color="#ff6b9a" mono>si b es 0 devolvés a; si no, llamás con b y a mod b</TopChip>
    <svg viewBox="0 0 720 1280" style={{position: 'absolute', inset: 0, width: '100%', height: '100%'}}>
      {nodes.map((n, i) => {
        const g = ease((t - n.at) / .35);
        if (g <= 0) return null;
        const y = 330 + i * 190;
        return <g key={i} opacity={g}>
          {i > 0 && <line x1={360} y1={y - 190 + 44} x2={360} y2={y - 44}
            stroke="#8f9bb3" strokeWidth={6} markerEnd="none"/>}
          <rect x={210} y={y - 44} width={300} height={88} rx={22}
            fill="#1c2a52" stroke="#ff6b9a" strokeWidth={5}/>
          <text x={360} y={y + 12} textAnchor="middle" fontSize={38} fontWeight={800}
            fill="#fff6ff" fontFamily={MONO}>{n.label}</text>
        </g>;
      })}
      {ans > 0 && <g opacity={ans}>
        <line x1={360} y1={330 + 2 * 190 + 44} x2={360} y2={330 + 3 * 190 - 44}
          stroke="#b6ff3d" strokeWidth={6}/>
        <rect x={260} y={330 + 3 * 190 - 44} width={200} height={88} rx={22}
          fill="#233d1c" stroke="#b6ff3d" strokeWidth={6}/>
        <text x={360} y={330 + 3 * 190 + 14} textAnchor="middle" fontSize={52}
          fontWeight={900} fill="#b6ff3d" fontFamily={MONO}>12</text>
      </g>}
    </svg>
  </div>;
}

// Speed: 48 trials vs 3 steps.
function SpeedPanel({f}) {
  if (f < at(8) + fps || f > at(9)) return null;
  const s = panelIn(f, at(8) + 4);
  const t = f / fps;
  const naive = clamp((t - 77.5) / 2.2);
  const count = Math.round(naive * 48);
  const eu = ease((t - 81.3) / .4);
  const million = ease((t - 84.0) / .4);
  return <div style={{position: 'absolute', inset: 0, opacity: s}}>
    <Dim/>
    <TopChip color="#ffd86b">¿qué tan rápido es?</TopChip>
    <div style={{position: 'absolute', top: 260, left: 70, right: 70}}>
      <div style={{fontSize: 30, fontWeight: 800, color: '#8f9bb3', marginBottom: 10}}>
        probar uno por uno</div>
      <div style={{height: 54, borderRadius: 14, background: '#131c3a',
          border: '3px solid #38486e', overflow: 'hidden'}}>
        <div style={{width: `${naive * 100}%`, height: '100%', background: '#ff6b9a'}}/>
      </div>
      <div style={{marginTop: 8, fontFamily: MONO, fontSize: 40, fontWeight: 900,
          color: '#ff6b9a'}}>{count} pruebas</div>
    </div>
    {eu > 0 && <div style={{position: 'absolute', top: 560, left: 70, right: 70, opacity: eu}}>
      <div style={{fontSize: 30, fontWeight: 800, color: '#8f9bb3', marginBottom: 10}}>Euclides</div>
      <div style={{display: 'flex', gap: 14}}>
        {[1, 2, 3].map(i =>
          <div key={i} style={{flex: 1, height: 54, borderRadius: 14, background: '#233d1c',
              border: '3px solid #b6ff3d', display: 'flex', alignItems: 'center',
              justifyContent: 'center', fontFamily: MONO, fontSize: 30, fontWeight: 900,
              color: '#b6ff3d'}}>✓</div>)}
      </div>
      <div style={{marginTop: 8, fontFamily: MONO, fontSize: 40, fontWeight: 900,
          color: '#b6ff3d'}}>3 pasos</div>
    </div>}
    {million > 0 && <div style={{position: 'absolute', bottom: 250, left: 0, right: 0,
        textAlign: 'center', opacity: million}}>
      <Chip size={30}>con números de un millón: pocas docenas de pasos</Chip>
    </div>}
  </div>;
}

function LoopPanel({f}) {
  if (f < at(9) + fps || f > at(10) + 6) return null;
  const s = panelIn(f, at(9) + 4);
  return <div style={{position: 'absolute', inset: 0, opacity: s}}>
    <Dim/>
    <TopChip color="#4dc8ff">mismo truco, otra forma</TopChip>
    <div style={{position: 'absolute', top: 230, left: 80, right: 80,
        background: 'rgba(28,42,82,.95)', borderRadius: 24, padding: '34px 36px',
        border: '4px solid #4dc8ff', fontFamily: MONO, fontSize: 34, fontWeight: 800,
        color: '#fff6ff', lineHeight: 1.75}}>
      <span style={{color: '#ff6b9a'}}>while</span> (b != 0) {'{'}<br/>
      &nbsp;&nbsp;t = b;<br/>
      &nbsp;&nbsp;b = a <span style={{color: '#ffd86b'}}>mod</span> b;<br/>
      &nbsp;&nbsp;a = t;<br/>
      {'}'}
    </div>
  </div>;
}

function Signoff({f}) {
  if (f < at(10)) return null;
  const s = panelIn(f, at(10));
  return <div style={{position: 'absolute', top: 130, left: 30, right: 30,
      textAlign: 'center', opacity: s, transform: `scale(${.7 + .3 * s})`}}>
    <div style={{fontSize: 68, fontWeight: 900, color: '#fff6ff', lineHeight: 1.1,
        textShadow: '0 6px 0 #4a2f6e, 0 12px 30px rgba(0,0,0,.5)'}}>
      ¡Ahora te toca <span style={{color: '#ffd86b'}}>a vos</span>!
    </div>
    <div style={{marginTop: 16, fontSize: 32, fontWeight: 800, color: '#4dc8ff'}}>
      repartí el atún en partes iguales
    </div>
  </div>;
}

function Film() {
  const f = useCurrentFrame();
  // Kittens pop in during the title and bounce at the signoff.
  const popAt = [0.5, 0.8, 1.1, 1.4, 1.7, 2.0, 2.3];
  return <Meadow n={7} popAt={popAt} happy={f >= at(10)} calmFrom={at(3)} calmTo={at(10)}>
    <TitleCard f={f}/>
    <StacksPanel f={f}/>
    <TwelvePanel f={f}/>
    <TapePanel f={f}/>
    <EuclidPanel f={f}/>
    <WhyPanel f={f}/>
    <ChainPanel f={f}/>
    <SpeedPanel f={f}/>
    <LoopPanel f={f}/>
    <Signoff f={f}/>
  </Meadow>;
}

registerRoot(() => <>
  <Composition id="EuclidesV" component={Film}
    width={720} height={1280} fps={fps} durationInFrames={Math.ceil(END * fps)}/>
</>);
