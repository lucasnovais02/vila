// O que os scripts de esqueleto têm em comum: onde estão as animações prontas, quais usamos, contas e leitura de .glb.
// Animações: Quaternius, Universal Animation Library. Os pacotes ficam em _Arquivo e só são lidos.
import fs from 'node:fs';import path from 'node:path';import{fileURLToPath}from'node:url';
export const RAIZ=path.join(path.dirname(fileURLToPath(import.meta.url)),'../..');
const PACOTES=path.join(RAIZ,'_Arquivo/Biblioteca de animacoes');
export const UAL1=path.join(PACOTES,'01 - Universal Animation Library[Standard]/Unreal-Godot/UAL1_Standard.glb');
export const UAL2=path.join(PACOTES,'02 - Universal Animation Library 2[Standard]/Unreal-Godot/UAL2_Standard.glb');

// nossa ação → [pacote, animação, repete]
export const ANIMACOES={parado:[1,'Idle_Loop',1],andar:[1,'Walk_Loop',1],correr:[1,'Jog_Fwd_Loop',1],carregar_andar:[2,'Walk_Carry_Loop',1],sentado:[1,'Sitting_Idle_Loop',1],segurar:[1,'Push_Loop',1],pular:[1,'Jump_Start',0],pousar:[1,'Jump_Land',0],concordar:[2,'Yes',0],negar:[2,'Idle_No_Loop',0]};

// ---------- contas
export const mul=(a,b)=>[a[3]*b[0]+a[0]*b[3]+a[1]*b[2]-a[2]*b[1],a[3]*b[1]-a[0]*b[2]+a[1]*b[3]+a[2]*b[0],a[3]*b[2]+a[0]*b[1]-a[1]*b[0]+a[2]*b[3],a[3]*b[3]-a[0]*b[0]-a[1]*b[1]-a[2]*b[2]];
export const inv=q=>[-q[0],-q[1],-q[2],q[3]],rot=(q,v)=>mul(mul(q,[...v,0]),inv(q)).slice(0,3);
export const som=(a,b)=>a.map((v,i)=>v+b[i]),sub=(a,b)=>a.map((v,i)=>v-b[i]),esc=(a,k)=>a.map(v=>v*k);
export const matriz=(q,p)=>{const c=[[1,0,0],[0,1,0],[0,0,1]].map(e=>rot(q,e));return[...c[0],0,...c[1],0,...c[2],0,...p,1]};

// ---------- leitura de .glb
export function ler(arq){const b=fs.readFileSync(arq),n=b.readUInt32LE(12),j=JSON.parse(b.subarray(20,20+n)),d=b.subarray(28+n);
 const dados=i=>{const a=j.accessors[i],v=j.bufferViews[a.bufferView],k={SCALAR:1,VEC2:2,VEC3:3,VEC4:4,MAT4:16}[a.type],T={5126:[4,'readFloatLE'],5125:[4,'readUInt32LE'],5123:[2,'readUInt16LE'],5121:[1,'readUInt8']}[a.componentType];
  const passo=v.byteStride||k*T[0],ini=(v.byteOffset||0)+(a.byteOffset||0),r=[];for(let x=0;x<a.count;x++)for(let c=0;c<k;c++)r.push(d[T[1]](ini+x*passo+c*T[0]));return r};
 const no={},anda=(i,P,Q)=>{const n=j.nodes[i],p=som(P,rot(Q,n.translation??[0,0,0])),q=mul(Q,n.rotation??[0,0,0,1]);no[n.name]={i,n,P:p,Q:q,local:n.translation??[0,0,0]};for(const c of n.children??[])anda(c,p,q)};
 for(const r of j.scenes[0].nodes)anda(r,[0,0,0],[0,0,0,1]);return{j,dados,no}}


// velocidade em que o pé não desliza: os arquivos _RM do pacote trazem o deslocamento gravado na raiz
export function passo(arq,nome,k){const pac=ler(arq.replace('.glb','_RM.glb')),a=pac.j.animations.find(a=>a.name==nome),c=a.channels.find(c=>pac.j.nodes[c.target.node].name=='root'&&c.target.path=='translation'),s=a.samplers[c.sampler],t=pac.dados(s.input),v=pac.dados(s.output),u=v.length-3;
 return+(Math.hypot(v[u]-v[0],v[u+1]-v[1],v[u+2]-v[2])/t[t.length-1]*k).toFixed(2)}
