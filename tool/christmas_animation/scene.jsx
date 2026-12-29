// Shared vertical backdrop for the explainer videos: a night meadow with
// kittens (three.js). The teaching happens in DOM panels on top.
import React, {useLayoutEffect, useRef} from 'react';
import {AbsoluteFill, useCurrentFrame} from 'remotion';
import * as T from 'three';
import {ball, group, kitten} from './models';

export const fps = 30;
export const sin = Math.sin;
export const clamp = (t) => Math.max(0, Math.min(1, t));
export const ease = (t) => (t = clamp(t)) * t * (3 - 2 * t);
export const MONO = '"JetBrains Mono", monospace';

function sky() {
  const cw = 360, ch = 640;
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
  ctx.arc(290, 70, 22, 0, Math.PI * 2); ctx.fill();
  const tex = new T.CanvasTexture(c); tex.colorSpace = T.SRGBColorSpace; return tex;
}

export function slots(n) {
  // Rows going back into the meadow, narrow at the back.
  const plan = {4: [2, 2], 7: [3, 4], 10: [3, 4, 3], 13: [3, 4, 3, 3]}[n] || [3, 4, 3];
  const out = [];
  plan.forEach((cnt, r) => {
    for (let k = 0; k < cnt; k++)
      out.push([(k - (cnt - 1) / 2) * 1.25 + (r % 2 ? .3 : 0), -.6 - r * 1.35]);
  });
  return out;
}

function makeScene(canvas, n) {
  const SLOTS = slots(n);
  const rw = 360, rh = 640;
  const renderer = new T.WebGLRenderer({canvas, antialias: true, preserveDrawingBuffer: true});
  renderer.setSize(rw, rh, false); renderer.outputColorSpace = T.SRGBColorSpace;
  const scene = new T.Scene(); scene.background = sky();
  scene.fog = new T.FogExp2('#9cc5cc', .040);
  const camera = new T.PerspectiveCamera(52, rw / rh, .1, 100);
  scene.add(new T.HemisphereLight('#fff1de', '#a7bace', 1.6));
  for (const [x, y, z, c, it] of [[-4, 7, 5, '#ffddab', 2.2], [4, 3, -4, '#9ee7ff', 1.9]]) {
    const l = new T.DirectionalLight(c, it); l.position.set(x, y, z); scene.add(l);
  }
  const world = group(scene);
  ball(world, '#b8d4c8', 0, -.9, -1, 13, .8, 7);
  const cats = [];
  for (let i = 0; i < n; i++) {
    const cat = kitten(world, i % 3);
    const [x, z] = SLOTS[i];
    cat.g.position.set(x, -.05, z);
    cat.g.rotation.y = -.2 + .4 * ((i * 37 % 10) / 10);
    cats.push(cat);
  }
  const baseScale = (i) => .66 - .03 * Math.floor(-(SLOTS[i][1] + .6) / 1.35);

  return {
    // popAt[i]: second when kitten i appears; happy: kittens bounce.
    draw(f, popAt = [], happy = false) {
      const t = f / fps;
      camera.position.set(.1 * sin(t * .21), 3.6 + .06 * sin(t * .33), 8.4);
      camera.lookAt(0, .9, -2.4);
      for (let i = 0; i < cats.length; i++) {
        const cat = cats[i];
        const pop = popAt[i] === undefined ? 0 : popAt[i];
        if (t < pop) { cat.g.visible = false; continue; }
        cat.g.visible = true;
        const s = ease((t - pop) / .5);
        cat.g.scale.setScalar(baseScale(i) * (0.2 + 0.8 * s));
        const [x, z] = SLOTS[i];
        const bounce = .10 * Math.abs(sin((t - pop) * 6)) * (1 - s)
          + (happy ? .06 * Math.abs(sin(t * 5 + i)) : 0);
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

// Film backdrop: kittens in the meadow. popAt/happy as in draw().
// calmFrom/calmTo (frames): interval where nothing in the 3D scene changes,
// so the WebGL canvas keeps its last painted frame (big render speedup).
export function Meadow({n = 7, popAt = [], happy = false, calmFrom = -1, calmTo = -1, children}) {
  const canvas = useRef(null), stage = useRef(null);
  const frame = useCurrentFrame();
  useLayoutEffect(() => { stage.current = makeScene(canvas.current, n); return () => stage.current.dispose(); }, []);
  useLayoutEffect(() => {
    if (calmFrom >= 0 && frame > calmFrom && frame < calmTo) return;
    stage.current.draw(frame, popAt, happy);
  }, [frame]);
  return <AbsoluteFill style={{background: '#101a3f'}}>
    <canvas ref={canvas} style={{width: 720, height: 1280}}/>
    {children}
  </AbsoluteFill>;
}
