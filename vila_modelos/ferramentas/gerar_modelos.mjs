// Gera os personagens e a caixa em .glb, sem dependências.
// Uso, a partir da raiz do projeto: node ferramentas/gerar_modelos.mjs
// Para criar um NPC novo, acrescente um item em "people" e rode de novo.
import fs from 'node:fs';import path from 'node:path';import{fileURLToPath}from'node:url';
const RAIZ=path.join(path.dirname(fileURLToPath(import.meta.url)),'..');
const CUBO=.0275; // metros. 64 cubos = 1,76 m. O cenário usa o dobro, 0,055
const D=[[1,0,0],[-1,0,0],[0,1,0],[0,-1,0],[0,0,1],[0,0,-1]];
const rgb=h=>{h=h.slice(1);if(h.length==3)h=[...h].map(c=>c+c).join('');return[0,2,4].map(i=>parseInt(h.substr(i,2),16)/255)};
const mix=(a,b,t)=>{const p=rgb(a),q=rgb(b);return'#'+p.map((v,i)=>Math.floor((v+(q[i]-v)*t)*255).toString(16).padStart(2,'0')).join('')};
const lin=c=>{c=Math.min(1,c);return c<=.04045?c/12.92:((c+.055)/1.055)**2.4};
const K=(x,y,z)=>(x+512)+(y+512)*1024+(z+512)*1048576;
const rnd=(x,y,z)=>{const s=Math.sin(x*12.99+y*78.23+z*37.72)*43758.5;return s-Math.floor(s)};
const sm=(x,y,z)=>{const X=Math.floor(x),Y=Math.floor(y),Z=Math.floor(z),f=t=>t*t*(3-2*t),a=f(x-X),b=f(y-Y),c=f(z-Z),l=(p,q,t)=>p+(q-p)*t,g=(i,j,k)=>rnd(X+i,Y+j,Z+k);
 return l(l(l(g(0,0,0),g(1,0,0),a),l(g(0,1,0),g(1,1,0),a),b),l(l(g(0,0,1),g(1,0,1),a),l(g(0,1,1),g(1,1,1),a),b),c)};
// q = cubos por unidade. Formas são descritas em unidades e amostradas na resolução escolhida.
const V=q=>{const m=new Map();return{m,q,
 put(x,y,z,c){c==null?m.delete(K(x,y,z)):m.set(K(x,y,z),c)},
 fill(x0,x1,y0,y1,z0,z1,f){for(let x=Math.floor(x0*q);x<x1*q;x++)for(let y=Math.floor(y0*q);y<y1*q;y++)for(let z=Math.floor(z0*q);z<z1*q;z++){const c=f((x+.5)/q,(y+.5)/q,(z+.5)/q);if(c)m.set(K(x,y,z),c)}return this},
 // seções [y, meia largura, meia profundidade, centro z]
 loft(cx,k,col,e=2.5){let W=0,d0=9e9,d1=-9e9;for(const a of k){W=Math.max(W,a[1]);const c=a[3]||0;d0=Math.min(d0,c-a[2]);d1=Math.max(d1,c+a[2])}
  return this.fill(cx-W-1,cx+W+1,k[0][0],k[k.length-1][0],d0-1,d1+1,(x,y,z)=>{let i=0;while(i<k.length-2&&y>k[i+1][0])i++;const a=k[i],b=k[i+1],t=Math.min(1,Math.max(0,(y-a[0])/(b[0]-a[0]))),l=j=>(a[j]||0)+((b[j]||0)-(a[j]||0))*t;
   return Math.pow(Math.abs(x-cx)/l(1),e)+Math.pow(Math.abs(z-l(3))/l(2),e)<=1?(typeof col=='function'?col(x,y,z):col):0})},
 box(x,y,z,w,h,d,c){return this.fill(x,x+w,y,y+h,z,z+d,typeof c=='function'?c:()=>c)},
 // pinta o cubo mais à frente
 face(x,y,w,h,c,out=0){const n=a=>Math.max(1,Math.round(a*q)),X=Math.round(x*q),Y=Math.round(y*q);for(let i=0;i<n(w);i++)for(let j=0;j<n(h);j++)for(let z=40;z>-40;z--)if(m.has(K(X+i,Y+j,z))){for(let o=0;o<=out;o++)m.set(K(X+i,Y+j,z+o),c);break}return this}}};
// tecido com dobras largas e barra escura
const cloth=(c,k=.16)=>{const a=[0,1,2,3].map(i=>mix(c,'#1c1418',k*i/3));return(x,y,z)=>a[Math.min(3,sm(x*.45+9,y*.22,z*.45)*4|0)]};

// ---------- malha
function mesh(v,noise=.03){const P=[],N=[],C=[],I=[],m=v.m;
 for(const[k,col]of m){const p=[(k&1023)-512,(k>>10&1023)-512,(k>>20)-512],c=rgb(col),r=1-noise+rnd(...p)*noise*2;
  for(const n of D){if(m.has(K(p[0]+n[0],p[1]+n[1],p[2]+n[2])))continue;
   const a=n.findIndex(e=>e),u=(a+1)%3,w=(a+2)%3,b=P.length/3,ao=[],o=p.map((e,i)=>e+n[i]),at=(i,j)=>{const z=[...o];z[u]+=i;z[w]+=j;return m.has(K(...z))?1:0};
   for(const[s,t]of[[0,0],[1,0],[1,1],[0,1]]){const e=[...p];e[a]+=n[a]>0?1:0;e[u]+=s;e[w]+=t;P.push(e[0]/v.q,e[1]/v.q,e[2]/v.q);N.push(...n);
    const x=at(s?1:-1,0),y=at(0,t?1:-1),z=at(s?1:-1,t?1:-1),f=1-.085*(x&&y?3:x+y+z);ao.push(f);C.push(...c.map(e=>lin(e*r*f)))}
   const i=ao[0]+ao[2]>=ao[1]+ao[3]?[0,1,2,0,2,3]:[1,2,3,1,3,0];if(n[a]<0)i.reverse();for(const e of i)I.push(e+b)}}
 return{P,N,C,I}}
const part=(p,v,x,y,z)=>{const g={pos:[x,y,z],filhos:[],mesh:v?mesh(v):null};p.filhos.push(g);return g};
// ---------- personagem, em unidades de 64 de altura, frente para +Z
function npc(o,q){const root={pos:[0,0,0],filhos:[],mesh:null},hip=part(root,0,0,32,0),sk=o.pele,sk2=mix(sk,'#7a2f22',.22),sh=cloth(o.camisa),pa=cloth(o.calca),bo=cloth(o.bota,.25),w=o.larg||1;
 const leg=X=>{const t=part(hip,V(q).loft(0,[[-17,2.3,2.4],[-15,2.5,2.6],[-6,3,3.2],[1.5,2.5,2.7]],pa),X,0,0);t.mesh.afina=.955;
  const s=part(t,V(q).loft(0,[[-13,1.8,2,-.1],[-6,2.4,2.6,-.4],[0,2.4,2.5],[1.6,2,2.1]],pa).loft(0,[[-14,2,2.3,-.1],[-6.2,2.7,2.9,-.4]],bo).loft(0,[[-7.2,2.9,3.1,-.4],[-6,2.9,3.1,-.4]],mix(o.bota,'#e8d2a8',.18)),0,-15,0);
  const f=part(s,V(q).loft(0,[[-3,2.3,4,1.6],[-1.4,2.2,3.7,1.4],[0,2,2.5,.2],[1.6,1.9,2.2,-.1]],bo).loft(0,[[-3,2.5,4.3,1.6],[-2.1,2.5,4.3,1.6]],mix(o.bota,'#120c0c',.55)),0,-14,0);return{t,s,f}};
 const L=leg(-3),R=leg(3);
 const up=part(hip,0,0,0,0),B=o.barriga||0;
 const tor=[[-2,5.9*w,3.8],[2,5.7*w,3.7+B*.6,B*.5],[6,5.2*w,3.4+B,B*.8],[11,6.3*w,3.8+B*.4,B*.2],[15,7*w,3.9],[18,6.6*w,3.2,-.2],[19.6,3.6,2.4,-.3]],fat=(k,d)=>k.map(a=>[a[0],a[1]+d,a[2]+d,a[3]||0]);
 const t=V(q).loft(0,tor,pa).loft(0,tor,(x,y,z)=>y>1.5?sh(x,y,z):0);
 if(o.saia)t.loft(0,[[-7,7.4,7.4],[-3,6.9,6.7],[0,6.2,5],[2,5.8,4]],(x,y,z)=>y<-5.9?mix(o.camisa,'#f0d9a0',.45):sh(x,y,z));
 else t.loft(0,[[-3.4,6.4*w,4.3+B*.5,B*.4],[2,5.9*w,3.9+B*.6,B*.5]],(x,y,z)=>Math.abs(x)>.6||z<0?sh(x,y,z):0);
 if(o.colete){const cl=cloth(o.colete,.22);t.loft(0,[[-(o.casaco||1),6.7*w,4.6+B*.5,B*.4],...fat(tor.slice(1),.6)],(x,y,z)=>(z<0||Math.abs(x)>1.1+Math.max(0,y-9)*.28)&&(Math.abs(x)<6.2*w||y<12)?cl(x,y,z):0)}
 t.loft(0,[[1.3,6.4*w,4.4+B*.7,B*.5],[2.9,6.3*w,4.3+B*.75,B*.55]],o.cinto).face(-1,1.4,2,1.4,'#b99a55');
 // gola aberta
 t.fill(-2,2,15,20,0,6,(x,y,z)=>0);
 if(o.lenco)t.loft(0,[[17.6,3.6,3.4,.1],[19.4,3.2,3.1,0],[20.6,2.7,2.8,0]],cloth(o.lenco,.2)).box(.2,14.6,3.2,1.8,3.4,1.2,o.lenco);
 else t.face(-1.5,16,3,2.4,sk).face(-.5,14.6,1,1.4,sk);
 part(up,t,0,0,0);
 const arm=S=>{const a=part(up,V(q).loft(0,[[-11.8,1.7,1.8],[-10,1.8,1.9],[-4,2.2,2.3],[0,2.5,2.6],[1.6,1.9,2]],sh),S*7.9*w,17.2,-.1);
  const f=part(a,V(q).loft(0,[[-9,1.15,1.35],[-3,1.7,1.8],[1.4,1.6,1.7]],sk).loft(0,o.manga?[[-8.6,1.6,1.7],[1.5,1.8,1.9]]:[[-2.4,2.1,2.2],[1.5,1.9,2]],sh)
   .loft(0,[[-12.4,.8,1.3,.3],[-11,1,1.7,.3],[-9,1,1.5,.1],[-8.4,.9,1.2]],sk).box(-S*1.2-.6,-11,1.2,1.2,2,1.1,sk),0,-10.5,0);return{a,f}};
 const aL=arm(-1),aR=arm(1);
 // cabeça
 const hd=[[1.2,2.3,2.5,1.2],[2.4,3.1,3.6,.7],[4.6,3.8,4.4,.2],[8,4.05,4.7,0],[10,3.7,4.3,-.2],[11.3,2.7,3.2,-.4],[12,1.4,1.8,-.5]],c=o.cabelo,hc=(()=>{const a=[c,mix(c,'#1a1014',.18),mix(c,'#1a1014',.34),mix(c,'#fff0d0',.12)];return(x,y,z)=>a[sm(x*.9,y*.25,z*.9+3)*4|0]})();
 const h=V(q).loft(0,[[-2.5,2.2,2.2,-.3],[3,2.1,2.3,-.2]],mix(sk,'#5a2a20',.12),2).loft(0,hd,sk,2.4);
 h.box(-4.7,5,-.8,1.1,2.4,1.7,sk2).box(3.6,5,-.8,1.1,2.4,1.7,sk2);
 if(q==1)h.face(-3,6,1,1,'#efe6da').face(2,6,1,1,'#efe6da').face(-2,6,1,1,o.olho).face(1,6,1,1,o.olho).face(-3,7,2,1,mix(sk,'#4a2018',.3)).face(1,7,2,1,mix(sk,'#4a2018',.3)).face(-3,8,2,1,o.sobr||c).face(1,8,2,1,o.sobr||c);
 else h.face(-3,8,2,1,o.sobr||c).face(1,8,2,1,o.sobr||c);
 h.face(-1,4.4,2,1.6,mix(sk,'#b0523c',.12),1).face(-1.5,3,3,.8,mix(sk,'#7c2a26',.5));
 const eyes=()=>{if(q<1){const y=Math.round(6*q);for(const x of[-2,1])for(let z=20;z>0;z--)if(h.m.has(K(x,y,z))){h.put(x,y,z,o.olho);break}}}; const cap=d=>hd.map(a=>[a[0]+(a[0]>9?d:0),a[1]+d,a[2]+d,a[3]]);
 if(o.tipo=='curto')h.loft(0,cap(.8),(x,y,z)=>y>9.4-(x>0?.9:0)&&z>0||z<=0&&y>5+(z+4)*.35&&!(Math.abs(x)>3.5&&y<7.4&&z>-1.2)||z<1.6&&y>7.6?hc(x,y,z):0,2.4).loft(-.6,[[11,3.6,3.6,.6],[12.6,2.8,2.8,.9],[13.4,1.5,1.8,1.2]],hc).loft(1.5,[[9,1.8,1.2,4],[11.4,1.8,1.5,3.6]],hc);
 if(o.tipo=='longo')h.loft(0,cap(.9),(x,y,z)=>y>9.6+Math.abs(x+1)*-.35&&z>0||z<=.8&&y>3?hc(x,y,z):0,2.4).loft(0,[[-9,2,1.1,-4.6],[-5,3.3,1.7,-4.4],[1,4.2,2.2,-3.6],[6,4.7,2.6,-2.8]],hc,2.2).loft(-4.1,[[-1.5,.7,1.1,.2],[3,.9,1.5,0],[8,.9,1.7,0]],hc,2).loft(4.1,[[-1.5,.7,1.1,.2],[3,.9,1.5,0],[8,.9,1.7,0]],hc,2).loft(0,[[-1.4,3.9,2.1,-4],[-.3,4,2.2,-3.9]],o.fita);
 if(o.tipo=='careca')h.loft(0,cap(.7),(x,y,z)=>z<.4&&y>3.4&&y<8.6-(z>-2?.6:0)&&!(Math.abs(x)>3.5&&z>-1.2&&y<7.4)?hc(x,y,z):0,2.4).loft(0,[[-5,1.1,1,3.4],[-2.5,2.5,1.7,3.2],[1,3.5,2.6,2.6],[4.4,4.1,3.3,1.9]],(x,y,z)=>z>.3&&!(Math.abs(x)<1.5&&y>3&&y<3.9)?hc(x,y,z):0,2.2).face(-2,3.9,4,.9,c,1);
 eyes();const H=part(up,h,0,20,0);
 const carga=part(up,null,0,4.2,11.2);
 return{root,hip,up,L,R,aL,aR,H,carga,curva:o.curva||0}}
const people=[
 {nome:'rapaz',tipo:'curto',pele:'#d9a27c',cabelo:'#7a4326',olho:'#33231d',camisa:'#d8ccb4',calca:'#6a5546',bota:'#4a3226',cinto:'#3d291e',colete:'#59634a',lenco:'#94453a'},
 {nome:'moca',tipo:'longo',pele:'#94603f',cabelo:'#2c2020',olho:'#1d1412',camisa:'#99483c',manga:1,calca:'#84735c',bota:'#54382a',cinto:'#46302a',saia:1,fita:'#d8b565',larg:.88,alt:.95},
 {nome:'velho',tipo:'careca',pele:'#dcae93',cabelo:'#c9c5bb',olho:'#33404a',camisa:'#b3a688',manga:1,calca:'#565547',bota:'#3b2d26',cinto:'#33251f',colete:'#5d4a3a',casaco:7,barriga:1.5,curva:.16,alt:.96}];

// ---------- poses. wf = andando, cf = carregando, ph = fase do passo, br = respiração
function pose(m,wf,cf,ph,br){const A=(m.saia?.38:cf?.4:.5)*wf,r=new Map(),set=(n,x=0,y=0,z=0)=>r.set(n,[x,y,z]);let up=0;
 for(const[l,f]of[[m.L,ph],[m.R,ph+Math.PI]]){const t=-A*Math.sin(f)-.06*wf,n=(.1+.85*Math.max(0,Math.cos(f)))*wf+cf*.06;set(l.t,t-cf*.03);set(l.s,n);set(l.f,-(t+n)*.75);up=Math.max(up,15*Math.cos(t)+14*Math.cos(t+n))}
 set(m.hip,0,Math.sin(ph)*.07*wf);set(m.up,m.curva+.04*wf-cf*.09,-Math.sin(ph)*.14*wf*(1-cf*.7));
 for(const[a,f,S]of[[m.aL,ph+Math.PI,-1],[m.aR,ph,1]]){set(a.a,(-A*.9*Math.sin(f)+.04)*(1-cf)-.62*cf,0,S*(.07*(1-cf)+.02*cf+br*.006));set(a.f,(-.18-wf*(.22+.18*Math.sin(f)))*(1-cf)-.95*cf)}
 set(m.H,-m.curva*.7+cf*.05+br*.012,Math.sin(ph)*.06*wf);return{r,y:up+3}}
const quat=([x,y,z])=>{const[a,b,c]=[x,y,z].map(v=>Math.cos(v/2)),[s,t,u]=[x,y,z].map(v=>Math.sin(v/2));return[s*b*c+a*t*u,a*t*c-s*b*u,a*b*u+s*t*c,a*b*c-s*t*u]};
// ---------- escrita do .glb
function glb(arq,raiz,esc,anims=[]){const J={asset:{version:'2.0',generator:'gerar_modelos.mjs'},scene:0,scenes:[{nodes:[0]}],nodes:[],meshes:[],materials:[{name:'voxel',pbrMetallicRoughness:{baseColorFactor:[1,1,1,1],metallicFactor:0,roughnessFactor:1}}],accessors:[],bufferViews:[],buffers:[]},B=[];let off=0,tri=0;
 const acc=(arr,type,n,ct=5126,target)=>{const b=Buffer.from((ct==5126?new Float32Array(arr):new Uint32Array(arr)).buffer);J.bufferViews.push({buffer:0,byteOffset:off,byteLength:b.length,...(target?{target}:{})});B.push(b);off+=b.length;
  const min=Array(n).fill(Infinity),max=Array(n).fill(-Infinity);const f=ct==5126?new Float32Array(arr):arr;for(let i=0;i<f.length;i++){const k=i%n;if(f[i]<min[k])min[k]=f[i];if(f[i]>max[k])max[k]=f[i]}
  J.accessors.push({bufferView:J.bufferViews.length-1,componentType:ct,count:arr.length/n,type,min,max});return J.accessors.length-1};
 const id=new Map(),add=n=>{const i=J.nodes.length,o={name:n.nome};J.nodes.push(o);id.set(n,i);o.translation=n.pos.map(v=>v*esc);
  if(n.mesh){const g=n.mesh,a=g.afina||1;tri+=g.I.length/3;J.meshes.push({name:n.nome,primitives:[{attributes:{POSITION:acc(g.P.map((v,k)=>v*esc*(k%3==1?1:a)),'VEC3',3,5126,34962),NORMAL:acc(g.N,'VEC3',3,5126,34962),COLOR_0:acc(g.C,'VEC3',3,5126,34962)},indices:acc(g.I,'SCALAR',1,5125,34963),material:0}]});o.mesh=J.meshes.length-1}
  if(n.filhos.length)o.children=n.filhos.map(add);return i};add(raiz);
 if(anims.length)J.animations=anims.map(({nome,dur,wf,cf,m})=>{const N=24,ts=[],fr=[];for(let i=0;i<=N;i++){ts.push(dur*i/N);const f=2*Math.PI*i/N;fr.push(pose(m,wf,cf,wf?f:0,wf?0:Math.sin(f)))}
  const t=acc(ts,'SCALAR',1),A={name:nome+'-loop',samplers:[],channels:[]},ch=(n,p,o)=>{A.samplers.push({input:t,output:o,interpolation:'LINEAR'});A.channels.push({sampler:A.samplers.length-1,target:{node:id.get(n),path:p}})};
  for(const n of fr[0].r.keys())ch(n,'rotation',acc(fr.flatMap(f=>quat(f.r.get(n))),'VEC4',4));
  ch(m.hip,'translation',acc(fr.flatMap(f=>[0,f.y*esc,0]),'VEC3',3));return A});
 J.buffers=[{byteLength:off}];let j=Buffer.from(JSON.stringify(J));j=Buffer.concat([j,Buffer.alloc((4-j.length%4)%4,32)]);const b=Buffer.concat(B),h=Buffer.alloc(20),c=Buffer.alloc(8);
 h.write('glTF',0);h.writeUInt32LE(2,4);h.writeUInt32LE(28+j.length+b.length,8);h.writeUInt32LE(j.length,12);h.writeUInt32LE(0x4E4F534A,16);c.writeUInt32LE(b.length,0);c.writeUInt32LE(0x004E4942,4);
 const p=path.join(RAIZ,arq);fs.mkdirSync(path.dirname(p),{recursive:true});fs.writeFileSync(p,Buffer.concat([h,j,c,b]));console.log(arq,(tri/1000).toFixed(1)+' mil triângulos')}
for(const o of people){const m=npc(o,1);m.saia=o.saia;
 const n=(g,s)=>g.nome=s;n(m.root,o.nome);n(m.hip,'quadril');n(m.up,'tronco');n(m.H,'cabeca');n(m.carga,'ponto_carga');
 for(const[l,s]of[[m.L,'d'],[m.R,'e']]){n(l.t,'coxa_'+s);n(l.s,'canela_'+s);n(l.f,'pe_'+s)}for(const[a,s]of[[m.aL,'d'],[m.aR,'e']]){n(a.a,'braco_'+s);n(a.f,'antebraco_'+s)}
 glb(`personagens/${o.nome}.glb`,m.root,CUBO*(o.alt||1),[['parado',4,0,0],['andar',1,1,0],['carregar_parado',4,0,1],['carregar_andar',1.25,1,1]].map(([nome,dur,wf,cf])=>({nome,dur,wf,cf,m})))}
const wd=cloth('#a3764a',.2),caixa={pos:[0,0,0],filhos:[],nome:'caixa',mesh:mesh(V(1).box(-6,0,-6,12,11,12,(x,y,z)=>{const n=[x+6,y,z+6].map((a,i)=>Math.min(a,(i==1?11:12)-a)).filter(a=>a<1.3).length;return n>1?'#6b4a30':Math.abs(y%2.75-.2)<.3&&n==1?'#7b5636':wd(x*2,y,z*2)}))};
glb('objetos/caixa.glb',caixa,CUBO);

// ---------- cenário, em cubos de 0,055 m
const CUBO_CENARIO=CUBO*2;
// O final do nome do nó diz à Godot para criar colisão: -col segue a malha, -convcol é um volume simples.
// chão: 546 x 546 cubos (30 x 30 m). Topo da grama em y=0, trilha um cubo abaixo
function chao(){const H=273,T=H*2,FUNDO=-18;
 const tons=['#66793a','#5f7237','#70823f','#596b35','#8f6f4b','#866745','#9a7953'].map(c=>rgb(c).map(lin)),terra=rgb('#6b4d35').map(lin);
 const novo=()=>({P:[],N:[],C:[],I:[]});
 // quad a partir de um canto e dois lados, com a frente em u x v
 const quad=(g,o,u,v,c)=>{const n=[u[1]*v[2]-u[2]*v[1],u[2]*v[0]-u[0]*v[2],u[0]*v[1]-u[1]*v[0]],l=Math.hypot(...n),b=g.P.length/3;
  for(const[s,t]of[[0,0],[1,0],[1,1],[0,1]]){for(let i=0;i<3;i++)g.P.push(o[i]+u[i]*s+v[i]*t);g.N.push(...n.map(e=>e/l));g.C.push(...c)}g.I.push(b,b+1,b+2,b,b+2,b+3)};
 const eixo=x=>55*Math.sin(x*.0137)+16*Math.sin(x*.036+1);
 // distância até a borda da trilha, negativa dentro dela
 const borda=(x,z)=>{const d=(eixo(x+1)-eixo(x-1))/2;return Math.abs(z-eixo(x))/Math.hypot(1,d)-12-sm(x*.09,3,z*.09)*7};
 const cor=new Int8Array(T*T),em=(x,z)=>cor[(z+H)*T+x+H];
 for(let z=-H;z<H;z++)for(let x=-H;x<H;x++){const n=sm(x*.045,1,z*.045)*.6+sm(x*.16,7,z*.16)*.4;
  cor[(z+H)*T+x+H]=borda(x,z)<0?4+Math.min(2,n*3|0):n<.36?3:n<.5?1:n<.65?0:2}
 const g=novo(),feito=new Uint8Array(T*T),alt=c=>c>3?-1:0;
 // junta cubos vizinhos da mesma cor em retângulos
 for(let z=0;z<T;z++)for(let x=0;x<T;x++){const i=z*T+x,c=cor[i];if(feito[i])continue;let w=1,d=1;
  while(x+w<T&&!feito[i+w]&&cor[i+w]==c)w++;
  for(;z+d<T;d++){let ok=true;for(let k=0;k<w&&ok;k++){const j=i+d*T+k;ok=!feito[j]&&cor[j]==c}if(!ok)break}
  for(let a=0;a<d;a++)for(let k=0;k<w;k++)feito[i+a*T+k]=1;
  quad(g,[x-H,alt(c),z-H],[0,0,d],[w,0,0],tons[c])}
 // degrau entre grama e trilha e beirada do mapa
 for(let z=-H;z<H;z++)for(let x=-H;x<H;x++){const c=em(x,z);if(c>3)continue;
  const baixo=(a,b)=>a<-H||a>=H||b<-H||b>=H||em(a,b)>3;
  if(baixo(x+1,z))quad(g,[x+1,-1,z+1],[0,0,-1],[0,1,0],tons[c]);if(baixo(x-1,z))quad(g,[x,-1,z],[0,0,1],[0,1,0],tons[c]);
  if(baixo(x,z+1))quad(g,[x,-1,z+1],[1,0,0],[0,1,0],tons[c]);if(baixo(x,z-1))quad(g,[x+1,-1,z],[-1,0,0],[0,1,0],tons[c])}
 const h=-1-FUNDO;quad(g,[H,FUNDO,H],[0,0,-T],[0,h,0],terra);quad(g,[-H,FUNDO,-H],[0,0,T],[0,h,0],terra);
 quad(g,[-H,FUNDO,H],[T,0,0],[0,h,0],terra);quad(g,[H,FUNDO,-H],[-T,0,0],[0,h,0],terra);
 // enfeites sem colisão: capim, flores e pedrinhas
 const e=novo(),bloco=(x,y,z,a,c)=>{quad(e,[x,y+a,z],[0,0,1],[1,0,0],c);quad(e,[x+1,y,z+1],[0,0,-1],[0,a,0],c);quad(e,[x,y,z],[0,0,1],[0,a,0],c);quad(e,[x,y,z+1],[1,0,0],[0,a,0],c);quad(e,[x+1,y,z],[-1,0,0],[0,a,0],c)};
 const verdes=['#74883f','#7f9346','#687c38'].map(c=>rgb(c).map(lin)),flores=['#e3c765','#e8dfcb','#c9705a'].map(c=>rgb(c).map(lin)),seixos=['#a39a88','#8d8678'].map(c=>rgb(c).map(lin));
 for(let z=-H+2;z<H-2;z++)for(let x=-H+2;x<H-2;x++){const r=rnd(x,11,z),b=borda(x,z),t=rnd(x,23,z);
  if(b<-2){if(r<.006)bloco(x,-1,z,1,seixos[t*2|0]);continue}
  if(b<0)continue;
  const m=sm(x*.07+40,5,z*.07),p=b<5?.09:m>.6?.1:.008;
  if(r<p){const a=1+(t*(m>.6?3:2)|0);bloco(x,0,z,a,verdes[rnd(x,31,z)*3|0]);if(a>1&&rnd(x,37,z)<.1)bloco(x,a,z,1,flores[sm(x*.03,9,z*.03)*3|0])}}
 return{pos:[0,0,0],nome:'raiz',filhos:[{pos:[0,0,0],nome:'chao-col',filhos:[],mesh:g},{pos:[0,0,0],nome:'enfeites',filhos:[],mesh:e}]}}
// pedra: volume arredondado com relevo. As medidas são metade da largura, altura e metade da profundidade
function pedra(rx,ry,rz,semente){const s=semente*31,cinza=['#857f78','#78736e','#938c82','#6c6865'],musgo=['#66743c','#5c6a38'];
 const v=V(1).fill(-rx-3,rx+3,-3,ry+3,-rz-3,rz+3,(x,y,z)=>{const r=Math.abs(x/rx)**2.6+Math.abs(Math.max(0,y)/ry)**2.6+Math.abs(z/rz)**2.6,n=sm(x*.16+s,y*.16,z*.16)*.75+sm(x*.4,y*.4+s,z*.4)*.2;
  if(r>1.25-n)return 0;const m=sm(x*.13,s,z*.13)*.6+y/ry*.5;return m>.78?musgo[rnd(x,y,z)*2|0]:cinza[sm(x*.22,y*.5+s,z*.22)*4|0]});
 return{pos:[0,0,0],nome:'raiz',filhos:[{pos:[0,0,0],nome:'pedra-convcol',filhos:[],mesh:mesh(v)}]}}
glb('cenario/chao.glb',chao(),CUBO_CENARIO);
glb('cenario/pedra_1.glb',pedra(17,19,14,1),CUBO_CENARIO);
glb('cenario/pedra_2.glb',pedra(24,15,17,2),CUBO_CENARIO);
glb('cenario/pedra_3.glb',pedra(13,27,12,3),CUBO_CENARIO);
