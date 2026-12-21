// "Los primos y las filas" — vertical explainer for w5l8 (primes, sqrt bound).
import React from 'react';
import {Composition, registerRoot, useCurrentFrame} from 'remotion';
import {Meadow, fps, ease, clamp} from './scene';
import {Chip, Dim, TopChip, panelIn} from './dom';

// Narration timing (seconds), measured on the Orus take.
const LINES = [[0.3, 4.32], [5.55, 6.28], [13.5, 8.91], [23.36, 6.65],
  [31.02, 7.75], [39.64, 17.53], [57.5, 5.83], [64.3, 10.33], [75.74, 17.01],
  [93.32, 7.51], [101.94, 10.59], [113.48, 3.87], [118.9, 2.47]]
  .map(([at, dur]) => ({at, dur}));
const END = LINES[12].at + LINES[12].dur + 1.2;
const at = (i) => LINES[i].at * fps;
const MONO = '"JetBrains Mono", monospace';
const sin = Math.sin;
const TAU = Math.PI * 2;

// A treat: small fish shape drawn in SVG-ish divs (a rounded dot with tail).
function Treat({size = 34, color = '#ff9d5c', opacity = 1}) {
  return <div style={{width: size, height: size * .72, position: 'relative', opacity}}>
    <div style={{position: 'absolute', left: 0, top: size * .12, width: size * .72,
        height: size * .48, borderRadius: '50%', background: color}}/>
    <div style={{position: 'absolute', right: 0, top: size * .12, width: 0, height: 0,
        borderTop: `${size * .24}px solid transparent`,
        borderBottom: `${size * .24}px solid transparent`,
        borderLeft: `${size * .34}px solid ${color}`}}/>
  </div>;
}

function TreatGrid({rows, cols, color = '#ff9d5c', size = 30, lit = true, gap = 5}) {
  return <div style={{display: 'inline-grid', gridTemplateColumns: `repeat(${cols}, ${size + 6}px)`,
      gap, padding: 8, opacity: lit ? 1 : .4}}>
    {Array.from({length: rows * cols}).map((_, i) =>
      <Treat key={i} size={size} color={color} opacity={1}/>)}
  </div>;
}

function TitleCard({f}) {
  const s = panelIn(f, 6);
  const out = 1 - ease((f - (at(1) + LINES[1].dur * fps - 30)) / 20);
  if (out <= 0) return null;
  return <div style={{position: 'absolute', inset: 0, display: 'flex', flexDirection: 'column',
      alignItems: 'center', justifyContent: 'flex-start', paddingTop: 210,
      opacity: Math.min(s, out), transform: `scale(${.6 + .4 * s})`}}>
    <div style={{fontSize: 74, fontWeight: 900, color: '#fff6ff', textAlign: 'center',
        textShadow: '0 6px 0 #4a2f6e, 0 12px 32px rgba(0,0,0,.5)', lineHeight: 1.08}}>
      Los primos y<br/><span style={{color: '#ffd86b'}}>las filas de atún</span>
    </div>
    <div style={{marginTop: 24}}><Chip color="#4dc8ff" size={28}>¿primo o no primo?</Chip></div>
  </div>;
}

// 12 treats as perfect rectangles, lighting with the voice.
function RectPanel({f}) {
  if (f < at(1) + 4 || f > at(2) + 2) return null;
  const s = panelIn(f, at(1) + 4);
  const t = f / fps;
  const spec = [
    {rows: 2, cols: 6, litAt: 6.4, label: '2 × 6'},
    {rows: 3, cols: 4, litAt: 8.2, label: '3 × 4'},
    {rows: 4, cols: 3, litAt: 10.0, label: '4 × 3'},
  ];
  const stamp = ease((t - 11.36) / .3);
  return <div style={{position: 'absolute', inset: 0, opacity: s}}>
    <Dim/>
    <TopChip color="#ff9d5c">doce premios, rectángulos perfectos</TopChip>
    <div style={{position: 'absolute', top: 250, left: 0, right: 0, display: 'flex',
        flexDirection: 'column', alignItems: 'center', gap: 30}}>
      {spec.map((sp, i) => {
        const lit = t >= sp.litAt;
        return <div key={i} style={{textAlign: 'center'}}>
          <div style={{display: 'inline-block', padding: 8, borderRadius: 14,
              border: `4px solid ${lit ? '#ff9d5c' : '#38486e'}`,
              background: 'rgba(28,42,82,.9)'}}>
            <TreatGrid rows={sp.rows} cols={sp.cols} lit={lit}/>
          </div>
          <div style={{marginTop: 6, fontFamily: MONO, fontSize: 30, fontWeight: 900,
              color: lit ? '#ffd86b' : '#38486e'}}>{lit ? sp.label : ''}</div>
        </div>;
      })}
    </div>
    {stamp > 0 && <div style={{position: 'absolute', bottom: 150, left: 0, right: 0,
        textAlign: 'center', opacity: stamp}}>
      <Chip size={30} color="#b6ff3d">un rectángulo perfecto</Chip>
    </div>}
  </div>;
}

// 7 treats: failed rows leave one loose.
function SevenPanel({f}) {
  if (f < at(2) + fps || f > at(3)) return null;
  const s = panelIn(f, at(2) + fps);
  const t = f / fps;
  const tries = [
    {at: 15.72, rows: 2, cols: 3, loose: 1, label: '2 filas completas… sobra 1'},
    {at: 17.72, rows: 3, cols: 2, loose: 1, label: '3 filas completas… sobra 1'},
    {at: 21.04, rows: 1, cols: 7, loose: 0, label: 'una sola fila'},
  ];
  return <div style={{position: 'absolute', inset: 0, opacity: s}}>
    <Dim/>
    <TopChip color="#4dc8ff">siete premios: no hay forma</TopChip>
    <div style={{position: 'absolute', top: 280, left: 0, right: 0, display: 'flex',
        flexDirection: 'column', alignItems: 'center', gap: 40}}>
      {tries.map((tr, i) => {
        const g = ease((t - tr.at) / .35);
        if (g <= 0) return null;
        const looseOn = tr.loose > 0;
        return <div key={i} style={{textAlign: 'center', opacity: g,
            transform: `translateY(${(1 - g) * 30}px)`}}>
          <div style={{display: 'inline-flex', alignItems: 'flex-end', gap: 8, padding: 8,
              borderRadius: 14, border: `4px solid ${looseOn ? '#ff5d5d' : '#4dc8ff'}`,
              background: 'rgba(28,42,82,.9)'}}>
            <TreatGrid rows={tr.rows} cols={tr.cols}/>
            {looseOn ? <div style={{border: '3px dashed #ff5d5d', borderRadius: 12, padding: 4}}>
              <Treat size={30} color="#ff5d5d"/>
            </div> : null}
          </div>
          <div style={{marginTop: 6, fontFamily: MONO, fontSize: 30, fontWeight: 900,
              color: looseOn ? '#ff8f8f' : '#4dc8ff'}}>{tr.label}</div>
        </div>;
      })}
    </div>
  </div>;
}

function PrimeDefPanel({f}) {
  if (f < at(3) || f > at(4) + 8) return null;
  const s = panelIn(f, at(3) + 2);
  return <div style={{position: 'absolute', inset: 0, opacity: s}}>
    <Dim/>
    <div style={{position: 'absolute', inset: 0, display: 'flex', flexDirection: 'column',
        alignItems: 'center', justifyContent: 'center', gap: 30}}>
      <div style={{fontSize: 44, fontWeight: 900, color: '#ffd86b',
          textShadow: '0 5px 0 #4a2f6e'}}>los primos</div>
      <div style={{fontSize: 38, fontWeight: 800, color: '#fff6ff', textAlign: 'center',
          maxWidth: 620, lineHeight: 1.5, background: 'rgba(28,42,82,.95)', padding: '30px 34px',
          borderRadius: 24, border: '4px solid #ffd86b'}}>
        solo se dividen entre <span style={{color: '#4dc8ff'}}>1</span> y entre{' '}
        <span style={{color: '#4dc8ff'}}>ellos mismos</span>,<br/>sin que sobre nada
      </div>
    </div>
  </div>;
}

// Trial division of 12 and 7.
function TrialPanel({f}) {
  if (f < at(4) + fps || f > at(5) + 12) return null;
  const s = panelIn(f, at(4) + 2);
  const t = f / fps;
  const rows = [
    {at: 39.34, txt: '12 ÷ 2 = 6 exacto', bad: true, big: true},
    {at: 43.9, txt: '7 ÷ 2: sobra 1'},
    {at: 46.72, txt: '7 ÷ 3: sobra 1'},
    {at: 48.54, txt: '7 ÷ 4: sobra 3'},
    {at: 50.4, txt: '7 ÷ 5: sobra 2'},
    {at: 51.7, txt: '7 ÷ 6: sobra 1'},
  ];
  const stamp = ease((t - 55.66) / .35);
  const cross = ease((t - 42.02) / .35);
  return <div style={{position: 'absolute', inset: 0, opacity: s}}>
    <Dim/>
    <TopChip color="#4dc8ff" mono>probás dividirlo entre 2, 3, 4…</TopChip>
    <div style={{position: 'absolute', top: 240, left: 0, right: 0, display: 'flex',
        flexDirection: 'column', alignItems: 'center', gap: 12}}>
      {rows.map((r, i) => {
        const g = ease((t - r.at) / .3);
        if (g <= 0) return null;
        const bad = r.bad && t >= r.at + .55;
        return <div key={i} style={{opacity: g, transform: `translateX(${(1 - g) * 50}px)`}}>
          <div style={{fontFamily: MONO, fontSize: r.big ? 40 : 34, fontWeight: 900,
              padding: '8px 22px', borderRadius: 14,
              background: 'rgba(28,42,82,.95)',
              border: `3px solid ${bad ? '#ff5d5d' : r.big ? '#38486e' : '#b6ff3d'}`,
              color: bad ? '#ff8f8f' : r.big ? '#8f9bb3' : '#eaffc9'}}>
            {r.txt}{bad ? '  ✗' : ''}
          </div>
        </div>;
      })}
      {cross > 0 && <div style={{opacity: cross, marginTop: 4}}>
        <Chip color="#ff5d5d" size={30}>12 no es primo</Chip>
      </div>}
    </div>
    {stamp > 0 && <div style={{position: 'absolute', bottom: 200, left: 0, right: 0,
        textAlign: 'center', opacity: stamp, transform: `scale(${1.7 - .7 * stamp})`}}>
      <div style={{display: 'inline-block', padding: '14px 38px', borderRadius: 18,
          border: '6px solid #b6ff3d', background: 'rgba(35,61,28,.9)', transform: 'rotate(-4deg)',
          fontSize: 46, fontWeight: 900, color: '#b6ff3d'}}>7 es PRIMO</div>
    </div>}
  </div>;
}

function TrickPanel({f}) {
  if (f < at(5) || f > at(6) + 6) return null;
  const s = panelIn(f, at(5) + 2);
  return <div style={{position: 'absolute', inset: 0, opacity: s}}>
    <Dim/>
    <div style={{position: 'absolute', inset: 0, display: 'flex', flexDirection: 'column',
        alignItems: 'center', justifyContent: 'center', gap: 30}}>
      <div style={{fontSize: 42, fontWeight: 900, color: '#ffd86b'}}>el gran truco</div>
      <div style={{fontSize: 36, fontWeight: 800, color: '#fff6ff', textAlign: 'center',
          maxWidth: 620, lineHeight: 1.5, background: 'rgba(28,42,82,.95)', padding: '30px 34px',
          borderRadius: 24, border: '4px solid #b6ff3d'}}>
        alcanza con probar hasta la{' '}
        <span style={{color: '#b6ff3d'}}>raíz cuadrada</span> del número
      </div>
    </div>
  </div>;
}

// Why sqrt: divisors come in pairs.
function PairsPanel({f}) {
  if (f < at(6) + fps || f > at(8) - fps) return null;
  const s = panelIn(f, at(6) + 4);
  const t = f / fps;
  const hi = ease((t - 69.2) / .4);
  return <div style={{position: 'absolute', inset: 0, opacity: s}}>
    <Dim/>
    <TopChip color="#4dc8ff">los divisores vienen de a pares</TopChip>
    <div style={{position: 'absolute', top: 280, left: 0, right: 0, display: 'flex',
        flexDirection: 'column', alignItems: 'center', gap: 34}}>
      <div style={{textAlign: 'center'}}>
        <div style={{display: 'inline-block', padding: 8, borderRadius: 14,
            border: '4px solid #ff9d5c', background: 'rgba(28,42,82,.9)'}}>
          <TreatGrid rows={3} cols={4}/>
        </div>
        <div style={{marginTop: 10, fontFamily: MONO, fontSize: 38, fontWeight: 900,
            color: '#fff6ff'}}>12 = 3 × 4</div>
      </div>
      {hi > 0 && <div style={{opacity: hi, textAlign: 'center', maxWidth: 640}}>
        <Chip size={30}>si el primer factor pasa de la raíz, su pareja es más chica…<br/>
          y esa ya la probaste antes</Chip>
      </div>}
    </div>
  </div>;
}

// 91 and 97 test grids.
function TestPanel({f}) {
  if (f < at(7) || f > at(10) - fps) return null;
  const s = panelIn(f, at(7) + 2);
  const t = f / fps;
  const rows = [
    {at: 84.0, txt: '91 ÷ 2: no', res: 'no'},
    {at: 85.16, txt: '91 ÷ 3: no', res: 'no'},
    {at: 86.38, txt: '91 ÷ 5: no', res: 'no'},
    {at: 87.76, txt: '91 ÷ 7 = 13 exacto', res: 'hit'},
  ];
  const rows97 = [
    {at: 94.14, txt: '97 ÷ 2 … ÷ 9: ninguno entra', res: 'ok'},
  ];
  const stamp91 = ease((t - 92.0) / .3);
  const stamp97 = ease((t - 97.32) / .35);
  const saving = ease((t - 99.04) / .5);
  const in97 = t >= 93.0;
  return <div style={{position: 'absolute', inset: 0, opacity: s}}>
    <Dim/>
    <TopChip color="#ffd86b" mono>{in97 ? '¿y el 97?' : 'solo probás del 2 al 9'}</TopChip>
    <div style={{position: 'absolute', top: 250, left: 0, right: 0, display: 'flex',
        flexDirection: 'column', alignItems: 'center', gap: 14}}>
      {!in97 && <>
        <div style={{fontFamily: MONO, fontSize: 54, fontWeight: 900, color: '#fff6ff',
            marginBottom: 6}}>91 <span style={{fontSize: 32, color: '#8f9bb3'}}>√91 ≈ 9,5</span></div>
        {rows.map((r, i) => {
          const g = ease((t - r.at) / .3);
          if (g <= 0) return null;
          const hit = r.res === 'hit';
          return <div key={i} style={{opacity: g}}>
            <div style={{fontFamily: MONO, fontSize: 36, fontWeight: 900,
                padding: '8px 24px', borderRadius: 14, background: 'rgba(28,42,82,.95)',
                border: `3px solid ${hit ? '#ff5d5d' : '#b6ff3d'}`,
                color: hit ? '#ff8f8f' : '#eaffc9'}}>{r.txt}</div>
          </div>;
        })}
        {stamp91 > 0 && <div style={{opacity: stamp91, marginTop: 8,
            transform: `scale(${1.6 - .6 * stamp91}) rotate(-4deg)`}}>
          <div style={{display: 'inline-block', padding: '12px 34px', borderRadius: 16,
              border: '6px solid #ff5d5d', background: 'rgba(58,20,32,.85)',
              fontSize: 44, fontWeight: 900, color: '#ff5d5d'}}>91 NO es primo</div>
        </div>}
      </>}
      {in97 && <>
        <div style={{fontFamily: MONO, fontSize: 54, fontWeight: 900, color: '#fff6ff',
            marginBottom: 6}}>97</div>
        {rows97.map((r, i) => {
          const g = ease((t - r.at) / .3);
          if (g <= 0) return null;
          return <div key={i} style={{opacity: g}}>
            <div style={{fontFamily: MONO, fontSize: 34, fontWeight: 900,
                padding: '8px 24px', borderRadius: 14, background: 'rgba(28,42,82,.95)',
                border: '3px solid #b6ff3d', color: '#eaffc9'}}>{r.txt}</div>
          </div>;
        })}
        {stamp97 > 0 && <div style={{opacity: stamp97, marginTop: 8,
            transform: `scale(${1.6 - .6 * stamp97}) rotate(3deg)`}}>
          <div style={{display: 'inline-block', padding: '12px 34px', borderRadius: 16,
              border: '6px solid #b6ff3d', background: 'rgba(35,61,28,.9)',
              fontSize: 44, fontWeight: 900, color: '#b6ff3d'}}>97 es PRIMO</div>
        </div>}
        {saving > 0 && <div style={{opacity: saving, marginTop: 20}}>
          <Chip size={32} mono>9 pruebas en vez de 95</Chip>
        </div>}
      </>}
    </div>
  </div>;
}

function CodePanel({f}) {
  if (f < at(10) || f > at(11) + 6) return null;
  const s = panelIn(f, at(9) + 4);
  return <div style={{position: 'absolute', inset: 0, opacity: s}}>
    <Dim/>
    <TopChip color="#4dc8ff">en código es un bucle</TopChip>
    <div style={{position: 'absolute', top: 270, left: 70, right: 70,
        background: 'rgba(28,42,82,.95)', borderRadius: 24, padding: '32px 34px',
        border: '4px solid #4dc8ff', fontFamily: MONO, fontSize: 31, fontWeight: 800,
        color: '#fff6ff', lineHeight: 1.7}}>
      <span style={{color: '#ff6b9a'}}>for</span> (i = 2;{' '}
      <span style={{color: '#b6ff3d'}}>i * i &lt;= n</span>; i++)<br/>
      &nbsp;&nbsp;<span style={{color: '#ff6b9a'}}>if</span> (n % i == 0)<br/>
      &nbsp;&nbsp;&nbsp;&nbsp;<span style={{color: '#ffd86b'}}>no es primo</span>;<br/>
      <span style={{color: '#8f9bb3'}}>// si terminó el bucle:</span><br/>
      <span style={{color: '#b6ff3d'}}>es primo</span>;
    </div>
  </div>;
}

// Edge cases: 0 and 1 are not prime, 2 is the only even prime.
function EdgePanel({f}) {
  if (f < at(11) + 6 || f > at(12) - 20) return null;
  const s = panelIn(f, at(10) + 4);
  const t = f / fps;
  const cards = [
    {at: 114.42, n: '0', ok: false},
    {at: 114.76, n: '1', ok: false},
    {at: 116.26, n: '2', ok: true},
  ];
  const note = ease((t - 116.9) / .4);
  return <div style={{position: 'absolute', inset: 0, opacity: s}}>
    <Dim/>
    <TopChip color="#ffd86b">ojo con los chiquitos</TopChip>
    <div style={{position: 'absolute', top: 330, left: 0, right: 0, display: 'flex',
        justifyContent: 'center', gap: 44}}>
      {cards.map((c, i) => {
        const g = ease((t - c.at) / .35);
        if (g <= 0) return null;
        return <div key={i} style={{opacity: g, transform: `scale(${.5 + .5 * g})`,
            width: 150, height: 190, borderRadius: 22,
            background: 'rgba(28,42,82,.95)',
            border: `5px solid ${c.ok ? '#b6ff3d' : '#ff5d5d'}`,
            display: 'flex', flexDirection: 'column', alignItems: 'center',
            justifyContent: 'center', gap: 12}}>
          <div style={{fontFamily: MONO, fontSize: 74, fontWeight: 900,
              color: '#fff6ff'}}>{c.n}</div>
          <div style={{fontSize: 28, fontWeight: 900,
              color: c.ok ? '#b6ff3d' : '#ff5d5d'}}>{c.ok ? 'PRIMO' : 'NO'}</div>
        </div>;
      })}
    </div>
    {note > 0 && <div style={{position: 'absolute', bottom: 320, left: 0, right: 0,
        textAlign: 'center', opacity: note}}>
      <Chip size={30}>el 2 es el único primo par de todos</Chip>
    </div>}
    {note > 0 && <div style={{position: 'absolute', bottom: 420, left: 60, right: 60,
        opacity: note, background: 'rgba(28,42,82,.95)', borderRadius: 20,
        padding: '18px 26px', border: '4px solid #ffd86b', fontFamily: MONO,
        fontSize: 30, fontWeight: 800, color: '#fff6ff', textAlign: 'center'}}>
      en el código: <span style={{color: '#ff6b9a'}}>if</span> (n &lt; 2){' '}
      <span style={{color: '#ffd86b'}}>no es primo</span>
    </div>}
  </div>;
}

function Signoff({f}) {
  if (f < at(12)) return null;
  const s = panelIn(f, at(12));
  return <div style={{position: 'absolute', top: 130, left: 30, right: 30,
      textAlign: 'center', opacity: s, transform: `scale(${.7 + .3 * s})`}}>
    <div style={{fontSize: 68, fontWeight: 900, color: '#fff6ff', lineHeight: 1.1,
        textShadow: '0 6px 0 #4a2f6e, 0 12px 30px rgba(0,0,0,.5)'}}>
      ¡Ahora te toca <span style={{color: '#ffd86b'}}>a vos</span>!
    </div>
    <div style={{marginTop: 16, fontSize: 32, fontWeight: 800, color: '#4dc8ff'}}>
      atrapá a los primos
    </div>
  </div>;
}

function Film() {
  const f = useCurrentFrame();
  const popAt = [0.5, 0.8, 1.1, 1.4, 1.7, 2.0, 2.3];
  return <Meadow n={7} popAt={popAt} happy={f >= at(12)} calmFrom={at(3)} calmTo={at(12)}>
    <TitleCard f={f}/>
    <RectPanel f={f}/>
    <SevenPanel f={f}/>
    <PrimeDefPanel f={f}/>
    <TrialPanel f={f}/>
    <TrickPanel f={f}/>
    <PairsPanel f={f}/>
    <TestPanel f={f}/>
    <CodePanel f={f}/>
    <EdgePanel f={f}/>
    <Signoff f={f}/>
  </Meadow>;
}

registerRoot(() => <>
  <Composition id="PrimosV" component={Film}
    width={720} height={1280} fps={fps} durationInFrames={Math.ceil(END * fps)}/>
</>);
