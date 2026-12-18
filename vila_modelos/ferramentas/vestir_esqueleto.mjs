// Dá a um personagem nosso um esqueleto igual ao da Universal Animation Library, com as nossas proporções,
// e copia para dentro dele as animações escolhidas. Cada peça de cubos fica presa inteira a um osso, então nada entorta.
// Uso, a partir da raiz do projeto: node vila_modelos/ferramentas/vestir_esqueleto.mjs 1-rapaz
// Animações: Quaternius, licença CC0. Os pacotes ficam em zOutros e só são lidos.
import fs from 'node:fs';import path from 'node:path';import{fileURLToPath}from'node:url';
const RAIZ=path.join(path.dirname(fileURLToPath(import.meta.url)),'../..');
const PACOTES=path.join(RAIZ,'zOutros/Biblioteca de animacoes');
const UAL1=path.join(PACOTES,'01 - Universal Animation Library[Standard]/Unreal-Godot/UAL1_Standard.glb');
const UAL2=path.join(PACOTES,'02 - Universal Animation Library 2[Standard]/Unreal-Godot/UAL2_Standard.glb');
let U=.0275; // cubo dos personagens, em metros. Muda com a altura de cada um

// nossa ação → [pacote, animação, repete]
const ANIMACOES={parado:[1,'Idle_Loop',1],andar:[1,'Walk_Loop',1],correr:[1,'Jog_Fwd_Loop',1],carregar_andar:[2,'Walk_Carry_Loop',1],sentado:[1,'Sitting_Idle_Loop',1],segurar:[1,'Push_Loop',1],pular:[1,'Jump_Start',0],pousar:[1,'Jump_Land',0],concordar:[2,'Yes',0],negar:[2,'Idle_No_Loop',0]};
const GESTOS={concordar:['neck_01','Head'],negar:['neck_01','Head']};
// ossos que usamos. Dedos ficam de fora: as nossas mãos são uma peça só
const LADOS=s=>['clavicle','upperarm','lowerarm','hand','thigh','calf','foot','ball'].map(o=>o+'_'+s);
const OSSOS=['root','pelvis','spine_01','spine_02','spine_03','neck_01','Head',...LADOS('l'),...LADOS('r')];

// ---------- contas
const mul=(a,b)=>[a[3]*b[0]+a[0]*b[3]+a[1]*b[2]-a[2]*b[1],a[3]*b[1]-a[0]*b[2]+a[1]*b[3]+a[2]*b[0],a[3]*b[2]+a[0]*b[1]-a[1]*b[0]+a[2]*b[3],a[3]*b[3]-a[0]*b[0]-a[1]*b[1]-a[2]*b[2]];
const inv=q=>[-q[0],-q[1],-q[2],q[3]],rot=(q,v)=>mul(mul(q,[...v,0]),inv(q)).slice(0,3);
const som=(a,b)=>a.map((v,i)=>v+b[i]),sub=(a,b)=>a.map((v,i)=>v-b[i]),esc=(a,k)=>a.map(v=>v*k);
const matriz=(q,p)=>{const c=[[1,0,0],[0,1,0],[0,0,1]].map(e=>rot(q,e));return[...c[0],0,...c[1],0,...c[2],0,...p,1]};

// ---------- leitura de .glb
function ler(arq){const b=fs.readFileSync(arq),n=b.readUInt32LE(12),j=JSON.parse(b.subarray(20,20+n)),d=b.subarray(28+n);
 const dados=i=>{const a=j.accessors[i],v=j.bufferViews[a.bufferView],k={SCALAR:1,VEC2:2,VEC3:3,VEC4:4,MAT4:16}[a.type],T={5126:[4,'readFloatLE'],5125:[4,'readUInt32LE'],5123:[2,'readUInt16LE'],5121:[1,'readUInt8']}[a.componentType];
  const passo=v.byteStride||k*T[0],ini=(v.byteOffset||0)+(a.byteOffset||0),r=[];for(let x=0;x<a.count;x++)for(let c=0;c<k;c++)r.push(d[T[1]](ini+x*passo+c*T[0]));return r};
 const no={},anda=(i,P,Q)=>{const n=j.nodes[i],p=som(P,rot(Q,n.translation??[0,0,0])),q=mul(Q,n.rotation??[0,0,0,1]);no[n.name]={i,n,P:p,Q:q,local:n.translation??[0,0,0]};for(const c of n.children??[])anda(c,p,q)};
 for(const r of j.scenes[0].nodes)anda(r,[0,0,0],[0,0,0,1]);return{j,dados,no}}

// ---------- esqueleto: orientação dos ossos igual à do pacote, posições nossas
function esqueleto(ual,nosso){const O=ual.no,N=n=>nosso.no[n].P,P={},quadril=N('quadril'),k=quadril[1]/O.thigh_l.P[1];
 P.root=[0,0,0];
 const coxas=[0,O.thigh_l.P[1],O.thigh_l.P[2]];P.pelvis=som([0,quadril[1],0],esc(sub(O.pelvis.P,coxas),k));
 const s=(N('cabeca')[1]-P.pelvis[1])/(O.Head.P[1]-O.pelvis.P[1]);
 for(const o of['spine_01','spine_02','spine_03','neck_01','Head','clavicle_l','clavicle_r'])P[o]=som(P.pelvis,esc(sub(O[o].P,O.pelvis.P),s));
 P.Head=N('cabeca');
 // no pacote, a pose de repouso tem os braços abertos: os nossos são medidos na mesma direção
 for(const[l,n,d]of[['l','e',1],['r','d',-1]]){const ombro=N('braco_'+n),c=N('coxa_'+n),braco=ombro[1]-N('antebraco_'+n)[1];
  P['upperarm_'+l]=ombro;P['lowerarm_'+l]=som(ombro,[d*braco,0,0]);P['hand_'+l]=som(P['lowerarm_'+l],[d*8.6*U,0,0]);
  P['thigh_'+l]=c;P['calf_'+l]=N('canela_'+n);P['foot_'+l]=N('pe_'+n);P['ball_'+l]=som(N('pe_'+n),[0,-2.4*U,4*U])}
 return{P,Q:Object.fromEntries(OSSOS.map(o=>[o,O[o].Q])),k}}

// ---------- cada peça no seu osso
function malha(nosso,E){const r={P:[],N:[],C:[],J:[],I:[]},alt=nosso.no.quadril.P[1];
 const abrir=d=>v=>d>0?[-v[1],v[0],v[2]]:[v[1],-v[0],v[2]],igual=v=>v; // braço caído → braço aberto
 const destino=(nome,c)=>{const[,parte,n]=/^(\w+?)(?:_([de]))?$/.exec(nome),l=n=='e'?'l':'r',d=n=='e'?1:-1;
  if(parte=='braco')return['upperarm_'+l,abrir(d),E.P['upperarm_'+l]];
  if(parte=='antebraco')return[c[1]<-8.6*U?'hand_'+l:'lowerarm_'+l,abrir(d),E.P['lowerarm_'+l]];
  if(parte=='coxa')return['thigh_'+l,igual];if(parte=='canela')return['calf_'+l,igual];if(parte=='pe')return['foot_'+l,igual];
  if(parte=='cabeca')return['Head',igual];
  return[c[1]<2.95*U?'pelvis':'spine_02',igual]}; // o tronco dobra na cintura
 for(const[nome,x]of Object.entries(nosso.no)){if(x.n.mesh===undefined)continue;
  for(const pr of nosso.j.meshes[x.n.mesh].primitives){const p=nosso.dados(pr.attributes.POSITION),nn=nosso.dados(pr.attributes.NORMAL),c=nosso.dados(pr.attributes.COLOR_0),ix=nosso.dados(pr.indices),kc=nosso.j.accessors[pr.attributes.COLOR_0].type=='VEC4'?4:3,base=r.P.length/3;
   for(let q=0;q<p.length/3;q+=4){const meio=[0,1,2].map(a=>(p[q*3+a]+p[q*3+3+a]+p[q*3+6+a]+p[q*3+9+a])/4),[osso,gira,origem=x.P]=destino(nome=='Mesh'||nome=='tronco'?'tronco':nome,meio);
    for(let v=q;v<q+4;v++){const l=p.slice(v*3,v*3+3);r.P.push(...som(origem,gira(l)));r.N.push(...gira(nn.slice(v*3,v*3+3)));r.C.push(...c.slice(v*kc,v*kc+3));r.J.push(OSSOS.indexOf(osso),0,0,0)}}
   for(const i of ix)r.I.push(i+base)}}
 return r}

// ---------- animações: giros iguais aos do pacote, e só o quadril sobe e desce, na nossa proporção
function animacao(pac,nome,E){const a=pac.j.animations.find(a=>a.name==nome);if(!a)throw Error('não achei '+nome);
 const canais=[];let dur=0;
 for(const c of a.channels){const osso=pac.j.nodes[c.target.node].name,s=a.samplers[c.sampler];if(!OSSOS.includes(osso)||osso=='root')continue;
  const t=pac.dados(s.input);dur=Math.max(dur,t[t.length-1]);
  if(c.target.path=='rotation')canais.push({osso,via:'rotation',t,v:pac.dados(s.output)});
  if(c.target.path=='translation'&&osso=='pelvis'){const base=pac.no.pelvis.local,nova=E.local.pelvis,v=pac.dados(s.output);canais.push({osso,via:'translation',t,v:v.map((x,i)=>nova[i%3]+(x-base[i%3])*E.k)})}}
 return{dur,canais}}
// parado com a carga: corpo da animação parada, braços da de carregar
const juntar=(corpo,bracos)=>{const b=o=>/clavicle|upperarm|lowerarm|hand/.test(o);
 return{dur:corpo.dur,canais:[...corpo.canais.filter(c=>!b(c.osso)),...bracos.canais.filter(c=>b(c.osso)).map(c=>({...c,t:[0,corpo.dur],v:[...c.v.slice(0,4),...c.v.slice(0,4)]}))]}};

// onde cada osso está em um momento da animação
function pose(an,E,quando){const L={};for(const c of an.canais){const k=c.via=='rotation'?4:3;let i=0;while(i<c.t.length-1&&c.t[i+1]<=quando)i++;(L[c.osso]??={})[c.via]=c.v.slice(i*k,i*k+k)}
 const G={};for(const o of OSSOS){const p=E.pai[o],g=p?G[p]:{P:[0,0,0],Q:[0,0,0,1]};G[o]={P:som(g.P,rot(g.Q,L[o]?.translation??E.local[o])),Q:mul(g.Q,L[o]?.rotation??E.giro[o])}}return G}
// velocidade em que o pé não desliza: os arquivos _RM do pacote trazem o deslocamento gravado na raiz
function passo(arq,nome,k){const pac=ler(arq.replace('.glb','_RM.glb')),a=pac.j.animations.find(a=>a.name==nome),c=a.channels.find(c=>pac.j.nodes[c.target.node].name=='root'&&c.target.path=='translation'),s=a.samplers[c.sampler],t=pac.dados(s.input),v=pac.dados(s.output),u=v.length-3;
 return+(Math.hypot(v[u]-v[0],v[u+1]-v[1],v[u+2]-v[2])/t[t.length-1]*k).toFixed(2)}

// ---------- escrita
function escrever(arq,nome,E,M,anims,extras,carga){const J={asset:{version:'2.0',generator:'vestir_esqueleto.mjs'},scene:0,scenes:[{nodes:[0]}],nodes:[],meshes:[],skins:[],materials:[{name:'voxel',pbrMetallicRoughness:{baseColorFactor:[1,1,1,1],metallicFactor:0,roughnessFactor:1}}],accessors:[],bufferViews:[],buffers:[],animations:[]},B=[];let off=0;
 const acc=(arr,type,k,ct=5126,target,norm)=>{const b=Buffer.from((ct==5126?new Float32Array(arr):ct==5125?new Uint32Array(arr):new Uint8Array(arr)).buffer),f=b.length%4?Buffer.concat([b,Buffer.alloc(4-b.length%4)]):b;
  J.bufferViews.push({buffer:0,byteOffset:off,byteLength:b.length,...(target?{target}:{})});B.push(f);off+=f.length;const a={bufferView:J.bufferViews.length-1,componentType:ct,count:arr.length/k,type,...(norm?{normalized:true}:{})};
  if(ct==5126){const v=new Float32Array(arr);a.min=Array(k).fill(Infinity);a.max=Array(k).fill(-Infinity);v.forEach((x,i)=>{const c=i%k;if(x<a.min[c])a.min[c]=x;if(x>a.max[c])a.max[c]=x})}
  J.accessors.push(a);return J.accessors.length-1};
 J.nodes.push({name:nome,children:[1,2,3],extras},{name:'corpo',mesh:0,skin:0},{name:'ponto_carga',translation:carga});
 const id=Object.fromEntries(OSSOS.map((o,i)=>[o,i+3]));
 for(const o of OSSOS){const f=OSSOS.filter(x=>E.pai[x]==o).map(x=>id[x]);J.nodes.push({name:o,translation:E.local[o],rotation:E.giro[o],...(f.length?{children:f}:{})})}
 J.meshes.push({name:'corpo',primitives:[{attributes:{POSITION:acc(M.P,'VEC3',3,5126,34962),NORMAL:acc(M.N,'VEC3',3,5126,34962),COLOR_0:acc(M.C,'VEC3',3,5126,34962),JOINTS_0:acc(M.J,'VEC4',4,5121,34962),WEIGHTS_0:acc(M.J.map((_,i)=>i%4?0:255),'VEC4',4,5121,34962,true)},indices:acc(M.I,'SCALAR',1,5125,34963),material:0}]});
 J.skins.push({skeleton:id.root,joints:OSSOS.map(o=>id[o]),inverseBindMatrices:acc(OSSOS.flatMap(o=>{const q=inv(E.Q[o]);return matriz(q,esc(rot(q,E.P[o]),-1))}),'MAT4',16)});
 for(const[n,{an,repete}]of Object.entries(anims)){const A={name:n+(repete?'-loop':''),samplers:[],channels:[]},tempos=new Map();
  for(const c of an.canais){const ch=c.t.join();if(!tempos.has(ch))tempos.set(ch,acc(c.t,'SCALAR',1));A.samplers.push({input:tempos.get(ch),output:acc(c.v,c.via=='rotation'?'VEC4':'VEC3',c.via=='rotation'?4:3),interpolation:'LINEAR'});A.channels.push({sampler:A.samplers.length-1,target:{node:id[c.osso],path:c.via}})}
  J.animations.push(A)}
 J.buffers=[{byteLength:off}];let j=Buffer.from(JSON.stringify(J));j=Buffer.concat([j,Buffer.alloc((4-j.length%4)%4,32)]);const b=Buffer.concat(B),h=Buffer.alloc(20),c=Buffer.alloc(8);
 h.write('glTF',0);h.writeUInt32LE(2,4);h.writeUInt32LE(28+j.length+b.length,8);h.writeUInt32LE(j.length,12);h.writeUInt32LE(0x4E4F534A,16);c.writeUInt32LE(b.length,0);c.writeUInt32LE(0x004E4942,4);
 fs.mkdirSync(path.dirname(arq),{recursive:true});fs.writeFileSync(arq,Buffer.concat([h,j,c,b]));return 28+j.length+b.length}

// ---------- vai
const nome=process.argv[2]??'1-rapaz',nosso=ler(path.join(RAIZ,`vila_modelos/personagens/${nome}.glb`)),pac={1:ler(UAL1),2:ler(UAL2)};
U*=nosso.no.quadril.P[1]/(32*U);
const E=esqueleto(pac[1],nosso);E.pai={};E.local={};E.giro={};
for(const o of OSSOS){const filho=pac[1].no[o].i,p=OSSOS.find(x=>(pac[1].no[x].n.children??[]).includes(filho));E.pai[o]=p;const q=p?E.Q[p]:[0,0,0,1],b=p?E.P[p]:[0,0,0];E.local[o]=rot(inv(q),sub(E.P[o],b));E.giro[o]=mul(inv(q),E.Q[o])}
const anims={};for(const[n,[p,orig,repete]]of Object.entries(ANIMACOES))anims[n]={an:animacao(pac[p],orig,E),repete};
anims.carregar_parado={an:juntar(anims.parado.an,anims.carregar_andar.an),repete:1};
const extras={gestos:GESTOS,...Object.fromEntries([['passo_andando','andar'],['passo_correndo','correr'],['passo_carregando','carregar_andar']].map(([n,a])=>[n,passo([UAL1,UAL2][ANIMACOES[a][0]-1],ANIMACOES[a][1],E.k)]))};
const m=pose(anims.carregar_parado.an,E,0),carga=[0,(m.hand_l.P[1]+m.hand_r.P[1])/2-.12,(m.hand_l.P[2]+m.hand_r.P[2])/2+.06];
const arq=`vila_modelos/personagens/${nome}-esqueleto.glb`,tam=escrever(path.join(RAIZ,arq),nome,E,malha(nosso,E),anims,extras,carga);
console.log(arq,(tam/1e6).toFixed(2)+' MB,',OSSOS.length,'ossos,',Object.keys(anims).length,'animações');console.log('  passo:',JSON.stringify(extras),'carga',carga.map(v=>v.toFixed(2)).join(' '));
