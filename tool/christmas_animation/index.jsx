import React, {useLayoutEffect, useRef} from 'react';
import {AbsoluteFill, Composition, registerRoot, useCurrentFrame} from 'remotion';
import * as T from 'three';
import {ball, box, group, kitten, obj, ring, tube} from './models';

const W = 960, H = 432, fps = 24, tau = Math.PI * 2;
const clamp = (t) => Math.max(0, Math.min(1, t));
const ease = (t) => (t = clamp(t)) * t * (3 - 2 * t);
const sin = Math.sin;
const palette = ['#f66e64', '#ffc96c', '#8cdbce', '#ffb8d4'];
const seed = (i) => ((Math.sin(i * 143.3 + 92.4) * 7854.3) % 1 + 1) % 1;
function glow(c, power) {
  return new T.MeshStandardMaterial({color: c, emissive: c, emissiveIntensity: power});
}
function sky(finale) {
  const c = document.createElement('canvas'); c.width = W; c.height = H;
  const ctx = c.getContext('2d');
  const g = ctx.createLinearGradient(0, 0, 0, H);
  g.addColorStop(0, finale ? '#1b1c4e' : '#102e48');
  g.addColorStop(.54, finale ? '#666194' : '#3b7782');
  g.addColorStop(1, '#b1d7ce'); ctx.fillStyle = g; ctx.fillRect(0, 0, W, H);
  for (let i = 0; i < 130; i++) {
    const x = seed(i) * W, y = seed(i + 150) * 255;
    ctx.fillStyle = `rgba(243,238,207,${.3 + seed(i + 20) * .65})`;
    ctx.beginPath(); ctx.arc(x, y, .4 + seed(i + 92) * 1.35, 0, tau); ctx.fill();
  }
  const moon = ctx.createRadialGradient(126, 64, 16, 126, 64, 68);
  moon.addColorStop(0, '#fff0ba85'); moon.addColorStop(1, '#fff0ba00');
  ctx.fillStyle = moon; ctx.fillRect(54, 0, 144, 140);
  ctx.fillStyle = '#fff2cf'; ctx.beginPath(); ctx.arc(126, 64, 19, 0, tau); ctx.fill();
  const tex = new T.CanvasTexture(c); tex.colorSpace = T.SRGBColorSpace; return tex;
}
function evergreen(p, x, z, h, decorated) {
  const g = group(p); g.position.set(x, 0, z); g.scale.setScalar(h / 2.8);
  box(g, '#875943', 0, .28, 0, .26, .55, .24);
  const shades = decorated ? ['#165e56', '#237967', '#439477'] : ['#376775', '#447e87', '#669ba0'];
  for (let n = 0; n < 3; n++) {
    const y = .9 + n * .63, r = .98 - .2 * n, height = 1.35 - n * .1;
    obj(g, new T.ConeGeometry(r, height, 12), shades[n], 0, y, 0);
    obj(g, new T.ConeGeometry(r * .68, height * .68, 12), '#def1e7', 0, y + height * .18, 0);
  }
  if (decorated) {
    const cable = [];
    for (let i = 0; i <= 80; i++) {
      const t = i / 80, a = t * tau * 2.4, r = .80 - .54 * t;
      const pt = [Math.cos(a) * r, .49 + t * 1.73, sin(a) * r]; cable.push(pt);
      if (i % 4 === 1) ball(g, glow(palette[(i >> 2) % 4], .65), ...pt, .069);
    }
    tube(g, '#e8bb70', cable, .019, 80);
  }
  return g;
}
function parcel(p, x, z, s, color, ribbon) {
  const g = group(p); g.position.set(x, 0, z); g.scale.setScalar(s);
  box(g, color, 0, .32, 0, .88, .62, .78, .055);
  box(g, ribbon, 0, .32, 0, .14, .64, .79, .02);
  const lid = group(g); lid.position.y = .65;
  box(lid, color, 0, 0, 0, .97, .15, .86, .045);
  box(lid, ribbon, 0, .013, 0, .145, .16, .87, .018);
  box(lid, ribbon, 0, .079, 0, .97, .018, .12, .008);
  for (const d of [-1, 1]) {
    const bow = ring(lid, ribbon, d * .111, .145, .01, .117, .031);
    bow.scale.set(1.25, .64, 1); bow.rotation.z = d * .55;
  }
  return lid;
}
function star(p) {
  const shape = new T.Shape();
  for (let i = 0; i <= 10; i++) {
    const a = (i / 10) * tau + Math.PI / 2, r = i % 2 ? .19 : .4;
    shape[i === 0 ? 'moveTo' : 'lineTo'](r * Math.cos(a), r * sin(a));
  }
  return obj(p, new T.ExtrudeGeometry(shape, {depth: .09, bevelThickness: .05,
    bevelSize: .035, bevelSegments: 3}), glow('#ffd166', .48));
}
function cabin(p) {
  const g = group(p); g.position.set(-3.8, -.03, -1.6); g.rotation.y = .27;
  box(g, '#ad6b4f', 0, .74, 0, 1.65, 1.45, 1.25);
  for (const side of [-1, 1]) {
    const roof = group(g); roof.position.set(.47 * side, 1.68, 0); roof.rotation.z = -side * .52;
    box(roof, '#ad4b52', 0, 0, 0, 1.16, .18, 1.62);
    box(roof, '#e2f0e6', 0, .1, 0, 1.2, .12, 1.65);
  }
  box(g, '#a24d48', .48, 1.99, -.29, .28, .75, .31);
  for (const side of [-1, 1]) {
    box(g, '#624751', side * .42, .90, .64, .45, .54, .07);
    box(g, glow('#ffc976', .65), side * .42, .90, .69, .36, .44, .05);
    box(g, '#945f4a', side * .42, .90, .73, .05, .45, .03);
    box(g, '#945f4a', side * .42, .90, .73, .36, .05, .03);
  }
}
function makeScene(canvas, finale) {
  const renderer = new T.WebGLRenderer({canvas, antialias: true, preserveDrawingBuffer: true});
  renderer.setSize(W, H, false); renderer.outputColorSpace = T.SRGBColorSpace;
  const scene = new T.Scene(); scene.background = sky(finale);
  scene.fog = new T.FogExp2('#9cc5cc', .048);
  const camera = new T.PerspectiveCamera(31, W / H, .1, 100);
  scene.add(new T.HemisphereLight('#fff1de', '#a7bace', 1.63));
  for (const [x,y,z,c,intensity] of [[-4,7,5,'#ffddab',2.25],[4,3,-4,'#9ee7ff',2]]) {
    const l = new T.DirectionalLight(c, intensity); l.position.set(x,y,z); scene.add(l);
  }
  const world = group(scene);
  ball(world, '#c8dce0', 0,-.62,-1,11,.65,6);
  for (let i=0;i<13;i++)
    evergreen(world,-8+i*1.35,-4.4-seed(i)*2,1.6+seed(i+8)*2,false);
  cabin(world);
  evergreen(world, 2.12, -.27, 2.98, true);
  parcel(world, 2.75,.7,.60,'#cf5a63','#ffd17b');
  parcel(world, 1.54,.64,.53,'#7f97b0','#ffd8b7');
  const lid = parcel(world, .12,.42,1.12,'#bc4054','#f4bb5f');
  const cat = kitten(world, finale ? 2 : 1);
  cat.g.scale.setScalar(1.06);
  // The guardian wears a ring of ice crystals; Luna wears a knitted cap.
  if (finale) {
    const band = ring(cat.head,'#8dd5e5',0,1.92,.05,.35,.055); band.rotation.x = Math.PI/2;
    for(let i=0;i<7;i++){
      const a=i*tau/7;
      obj(cat.head,new T.OctahedronGeometry(.15),'#97e5ee',.32*Math.cos(a),2.05,.05+.31*sin(a)).scale.y=1.55;
    }
  } else {
    const hat = obj(cat.head,new T.ConeGeometry(.41,.63,32),'#cc4954',.045,2.15,.035); hat.rotation.z=-.20;
    const cuff = ring(cat.head,'#fff1d8',0,1.90,.035,.365,.074); cuff.rotation.x=Math.PI/2;
    ball(cat.head,'#fff3da',.11,2.47,.035,.105);
  }
  const reward = star(world);
  const shade = (x,z,w,d) => ball(world,'#a6bdc7',x,.031,z,w,.017,d);
  shade(-1.30,.21,.71,.38); shade(.14,.46,.70,.50); shade(2.1,-.2,1.04,.68);
  const flakes = new Float32Array(240*3);
  const geo = new T.BufferGeometry(); geo.setAttribute('position', new T.BufferAttribute(flakes,3));
  scene.add(new T.Points(geo,new T.PointsMaterial({color:'#f0fcff',size:.036,transparent:true,opacity:.80})));
  const motes = Array.from({length: 16}, (_,i)=>ball(world,glow(i%2?'#fff3a1':'#ffbb75',.68),0,0,0,.028));
  return {
    draw(f) {
      const t=f/fps, lift=ease((t-.65)/.75), flight=ease((t-1.3)/1.85);
      camera.position.set(-.57+ease(t/3.7)*.93,2.40+.15*ease(t/2),8.18-.42*ease(t/3.8));
      camera.lookAt(.03,1.65,-.05);
      cat.g.position.set(-1.40 + (finale ? .05 : -.85*(1-ease(t/1.10))),.04+.22*Math.abs(sin(t*7))* (1-ease(t/1.16)) + .22*sin(Math.PI*clamp((t-1.1)/.64)),.32);
      cat.g.rotation.y=.16+.32*ease(t/1.35)-.35*ease((t-2.3)/.85);
      cat.head.rotation.z=.12*sin(t*2.4); cat.tail.rotation.y=.26*sin(t*4);
      for(const eye of cat.eyes) eye.scale.y=1-.93*Math.pow(Math.max(0,Math.cos((t-.62)*3.18)),68);
      lid.position.set(.50*lift,.65+.94*lift+.12*sin(Math.PI*flight),-.18*lift);
      lid.rotation.set(.65*lift,.21*lift,-.54*lift);
      const s=ease((t-.87)/.56);
      reward.scale.setScalar(s * (finale ? 1 : .67));
      reward.position.set(.12+(finale?2.0*flight:0),.77+1.03*s+(finale?1.37*flight+.69*sin(Math.PI*flight):.09*sin(t*3)),.59-.80*(finale?flight:0));
      reward.rotation.y=.32 + 3.1*(1-s)+ (finale?sin(Math.PI*flight)*3.9:.29*sin(t*2.5));
      motes.forEach((m,i)=>{
        const q=(t*.64+seed(i))%1, a=i*2.4+t*.5;
        m.position.set(reward.position.x+(q*.75+.12)*Math.cos(a),reward.position.y+.9*q-.30,reward.position.z+.36*sin(a));
        m.scale.setScalar(.033*s*sin(q*Math.PI));
      });
      for(let i=0;i<240;i++){
        flakes[i*3]= (seed(i+40)-.5)*15+.23*sin(t+i);
        flakes[i*3+1]=6-((seed(i+360)*6+t*(.40+.45*seed(i+50)))%6);
        flakes[i*3+2]=(seed(i+620)-.55)*9;
      }
      geo.attributes.position.needsUpdate=true; renderer.render(scene,camera);
    },
    dispose(){scene.background.dispose();scene.traverse(o=>o.geometry?.dispose());renderer.dispose();}
  };
}
function Film({finale}) {
  const canvas=useRef(null), stage=useRef(null), frame=useCurrentFrame();
  useLayoutEffect(()=>{stage.current=makeScene(canvas.current,finale);return()=>stage.current.dispose();},[finale]);
  useLayoutEffect(()=>{stage.current.draw(frame);},[frame,finale]);
  return <AbsoluteFill><canvas ref={canvas} style={{width:W,height:H}}/></AbsoluteFill>;
}
registerRoot(()=> <>{[['Workshop',false,96],['NorthStar',true,112]].map(([id,finale,n])=>
  <Composition key={id} id={id} component={Film} defaultProps={{finale}} width={W} height={H} fps={fps} durationInFrames={n}/>)}</>);
