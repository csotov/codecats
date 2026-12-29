import * as T from 'three';
import {RoundedBoxGeometry} from 'three/examples/jsm/geometries/RoundedBoxGeometry.js';

const PI=Math.PI;
const materials=new Map();
function paint(col,rough=.55,metal=0){
  const k=[col,rough,metal].join('/');
  if(!materials.has(k))materials.set(k,new T.MeshStandardMaterial({color:col,roughness:rough,metalness:metal}));
  return materials.get(k);
}
function obj(p,geo,mat,x=0,y=0,z=0){
  const m=new T.Mesh(geo,typeof mat==='string'?paint(mat):mat);
  m.position.set(x,y,z);p.add(m);return m;
}
const sphere=new T.SphereGeometry(1,28,20);
function ball(p,c,x,y,z,a,b=a,d=a){
  const m=obj(p,sphere,c,x,y,z);m.scale.set(a,b,d);return m;
}
function box(p,c,x,y,z,w,h,d,r=.08){
  return obj(p,new RoundedBoxGeometry(w,h,d,3,Math.min(w/2,h/2,d/2,r)),c,x,y,z);
}
function tube(p,c,coords,r,steps=18){
  const pts=coords.map(v=>new T.Vector3(...v));
  return obj(p,new T.TubeGeometry(new T.CatmullRomCurve3(pts),steps,r,8,false),c);
}
function group(p){const g=new T.Group();p.add(g);return g;}
function ring(p,c,x,y,z,r,minor){
  return obj(p,new T.TorusGeometry(r,minor,10,96),c,x,y,z);
}
function ear(p,x,fur,sign){
  const g=group(p);g.position.set(x,1.71,.02);g.rotation.z=-sign*.19;
  function leaf(w,h,d,mat,z){
    const s=new T.Shape();s.moveTo(-w*.49,0);s.quadraticCurveTo(-w*.6,h*.09,-w*.25,h*.65);
    s.quadraticCurveTo(0,h*1.22,w*.18,h*.85);s.quadraticCurveTo(w*.62,.06,w*.49,0);s.quadraticCurveTo(0,-.06,-w*.49,0);
    return obj(g,new T.ExtrudeGeometry(s,{depth:d,bevelEnabled:true,bevelSegments:4,steps:1,bevelSize:w*.09,bevelThickness:w*.10,curveSegments:10}),mat,0,mat===fur?0:.05,z);
  }
  leaf(.40,.48,.14,fur,-.04);leaf(.23,.31,.028,'#ffaca9',.137);return g;
}
const breeds=[
  ['#92c8d0','#426a83','#e4f5e8','#ffc65d'],
  ['#f9b269','#a76347','#ffead5','#6fd2ae'],
  ['#b4a1df','#706393','#f7e7f9','#ff9b78'],
];
function kitten(parent,id){
  const [fur,stripe,cream,band]=breeds[id];
  const g=group(parent),body=group(g);
  ball(body,fur,0,.63,-.06,.46,.57,.40);
  ball(body,cream,0,.60,.267,.309,.36,.095);
  const tail=group(body);tail.position.set(.28,.45,-.2);
  tube(tail,fur,[[0,0,0],[.33,-.05,-.13],[.56,.08,-.19],[.61,.34,-.18],[.57,.5,-.14]],.114);
  ball(tail,stripe,.567,.51,-.14,.114,.126,.114);
  for(const s of [-1,1]){
    ball(body,fur,s*.285,.205,-.03,.239,.195,.265);
    ball(body,cream,s*.204,.125,.246,.157,.123,.220);
    for(let j=-1;j<=1;j+=2)ball(body,'#e6cec3',s*.204+j*.040,.106,.454,.010,.025,.008);
  }
  const head=group(body);
  ball(head,fur,0,1.45,.033,.647,.538,.489);
  const ears=[ear(head,-.427,fur,-1),ear(head,.427,fur,1)];
  for(const s of [-1,1]){
    ball(head,cream,s*.105,1.332,.48,.15,.105,.06);
    const cheek=ball(head,'#edabad',s*.408,1.374,.405,.106,.045,.023);
    cheek.rotation.y=s*.52;
    for(let j=0;j<2;j++){
      tube(head,'#695e75',[[s*.49,1.342-j*.054,.376],[s*.593,1.355-j*.065,.39],[s*.704,1.372-j*.078,.37]],.009);
    }
  }
  const eyes=[];
  for(const s of [-1,1]){
    const eye=group(head);eye.position.set(s*.249,1.51,.465);eye.rotation.y=s*.2;eyes.push(eye);
    ball(eye,'#312e45',0,0,0,.082,.106,.048);
    ball(eye,'#fff6e7',-.020,.034,.041,.025,.028,.012);
    ball(eye,'#a5d9df',.018,-.042,.039,.015,.012,.008);
  }
  ball(head,'#c67e88',0,1.411,.531,.061,.037,.028);
  for(const s of [-1,1])tube(head,'#5e4b5e',[[0,1.394,.536],[0,1.357,.533],[s*.041,1.342,.537],[s*.073,1.356,.533]],.010);
  for(let j=-1;j<=1;j++){
    const x=j*.124;
    tube(head,stripe,[[x*1.25,1.938,.19],[x*1.14,1.892,.285],[x,1.826+(j===0?-.037:0),.369+(j===0?.033:0)]],j===0?.031:.025);
  }
  const collar=ring(body,band,0,1.024,.015,.355,.060);collar.rotation.x=PI/2;
  ball(body,band,-.068,.964,.354,.143,.115,.057);
  ball(body,'#ffde84',0,.916,.375,.07,.071,.035);
  return {g,eyes,ears,head,tail};
}

export {obj, ball, box, tube, ring, group, kitten};
