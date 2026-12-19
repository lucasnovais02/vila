// Prepara as peças de pessoa: de cada modelo saem uma cabeça e um corpo que servem em todos os outros.
// Cada modelo é preparado uma vez só. Quem junta as peças é o jogo, em montagem.gd, lendo dados/npcs.json.
// Uso, a partir da raiz do projeto: node vila_modelos/ferramentas/fazer_pecas.mjs        (todos, ou só os nomes informados)
//
// O que torna as peças iguais, e por que tudo encaixa:
// - O pescoço é cortado no ponto mais fino e levado à mesma medida, a do encaixe.json, com o osso da cabeça bem no centro do corte.
// - Os ossos têm a mesma direção em todos, então a cabeça de um se mexe certo no corpo de outro.
// - Os movimentos são do corpo, acertados para o tamanho dele por animar_de_fora.mjs: braço curto ou comprido, a mão chega na caixa.
// - O pescoço e o osso do quadril ficam na altura do tipo de corpo, masculino ou feminino. O encaixe é o mesmo nos dois.
// - Peso, barriga e outras medidas são deformações guardadas no corpo. O pescoço nunca muda, para o encaixe não se perder.
// - A pele é marcada na imagem, e o cabelo e os tecidos, na malha. O jogo muda as cores na hora.
import fs from 'node:fs';import path from 'node:path';
import{RAIZ,BIBLIOTECA,tabela}from'./tabelas.mjs';import{ler,mul,inv,rot,sub,matriz}from'./animacoes_prontas.mjs';import{gravar}from'./glb.mjs';import{abrir,fechar}from'./png.mjs';import{converter}from'./godot.mjs';import{separarChapeu}from'./separar_chapeu.mjs';import{deslocamentos}from'./medidas.mjs';import os from'node:os';import{execFileSync}from'node:child_process';

// O que muda de um modelo para outro está em vila_modelos/tabelas/, e não aqui. Ver "As tabelas dos modelos", em _Docs/estrutura.md
const CORPOS=tabela('corpos'),ENCAIXE=tabela('encaixe'),MODELOS=tabela('modelos'),MEDIDAS=tabela('medidas');
const PADRAO=ENCAIXE.referencia,ALTURA=ENCAIXE.altura_da_pessoa,IMAGEM=ENCAIXE.lado_da_imagem;
const ANEL=[ENCAIXE.pescoco_meia_largura,ENCAIXE.pescoco_meia_fundura],VOLTA=ENCAIXE.distancia_ate_voltar_ao_normal,PESCOCO=ENCAIXE.osso_do_pescoco_abaixo_do_corte,SOBRA=ENCAIXE.corpo_entra_na_cabeca/ALTURA;
const mediana=v=>[0,1,2].map(k=>v.map(c=>c[k]).sort((a,b)=>a-b)[v.length>>1]),soma=c=>c[0]+c[1]+c[2]||1;
// duas cores são do mesmo material se a proporção entre vermelho, verde e azul é parecida, mesmo na sombra
const parecida=(a,b,tom,luz)=>Math.abs(a[0]/soma(a)-b[0]/soma(b))<tom&&Math.abs(a[2]/soma(a)-b[2]/soma(b))<tom&&soma(a)/soma(b)>1/luz&&soma(a)/soma(b)<luz;

const brilho=c=>{const l=c.map(v=>(v/=255)<=.04045?v/12.92:((v+.055)/1.055)**2.4);return .2126*l[0]+.7152*l[1]+.0722*l[2]};

// ossos que só alguns têm viram o osso em que estão presos
const A_MAIS={Tail:'Hips',TailTip:'Hips'};
// metade dos modelos guarda a imagem em .jpg
function emPng(b,nome){if(b[0]!=0xFF)return b;const jpg=path.join(os.tmpdir(),'vila_'+nome+'.jpg');if(!fs.existsSync(jpg)||fs.statSync(jpg).size!=b.length)fs.writeFileSync(jpg,b);return fs.readFileSync(converter(jpg,nome+'.png'))}
function abrirModelo(nome){const linha=MODELOS[nome];if(!linha)throw Error(nome+' não está em modelos.json');const arq=path.join(BIBLIOTECA,linha.arquivo),m=ler(arq),A=m.j.meshes[0].primitives[0].attributes,em=(k,n)=>{const v=m.dados(A[k]);return[...Array(v.length/n)].map((_,i)=>v.slice(i*n,i*n+n))};
 const b=fs.readFileSync(arq),bin=b.subarray(28+b.readUInt32LE(12)),bv=m.j.bufferViews[m.j.images[0].bufferView],img=abrir(emPng(bin.subarray(bv.byteOffset??0,(bv.byteOffset??0)+bv.byteLength),path.basename(arq,'.glb'))),ossos=m.j.skins[0].joints.map(i=>A_MAIS[m.j.nodes[i].name]??m.j.nodes[i].name);
 const M={nome,linha,tipo:CORPOS[linha.corpo],m,img,ossos,P:em('POSITION',3),N:em('NORMAL',3),T:em('TEXCOORD_0',2),Jo:em('JOINTS_0',4),W:em('WEIGHTS_0',4),I:m.dados(m.j.meshes[0].primitives[0].indices)};
 M.cor=(u,v)=>{const k=(Math.min(img.h-1,Math.max(0,v*img.h|0))*img.w+Math.min(img.w-1,Math.max(0,u*img.w|0)))*3;return[img.rgb[k],img.rgb[k+1],img.rgb[k+2]]};
 M.peso=(i,re)=>M.W[i].reduce((s,w,k)=>s+(re.test(ossos[M.Jo[i][k]])?w:0),0);
 M.tri=[];for(let i=0;i<M.I.length;i+=3){const v=[M.I[i],M.I[i+1],M.I[i+2]];M.tri.push({v,c:M.cor(...[0,1].map(k=>v.reduce((s,a)=>s+M.T[a][k],0)/3)),y:v.reduce((s,a)=>s+M.P[a][1],0)/3,cab:v.reduce((s,a)=>s+M.peso(a,/^Head/),0)/3})}
 if(linha.chapeu){const s=separarChapeu(m,bin,linha.chapeu),fica=new Set();for(let i=0;i<s.ficam.length;i+=3)fica.add(s.ficam.slice(i,i+3).join());M.tri=M.tri.filter(t=>fica.has(t.v.join()));M.chapeu=s}
 const H=m.no.Head.P;
 M.fios=linha.cabelos.map(c=>[c.cor,c.desce_ate,c.sombra]);const eFio=(c,y)=>M.fios.some(([cor,ate,luz])=>y>ate&&parecida(c,cor,luz>2?.12:.055,luz));
 const rosto=M.tri.filter(t=>t.cab>.8&&t.v.every(a=>M.N[a][2]>.5&&Math.abs(M.P[a][0])<.035)&&t.y>H[1]-.01&&t.y<H[1]+.05&&!eFio(t.c,t.y));M.pele=linha.pele??mediana(rosto.map(t=>t.c));
 // a imagem é feita de recortes. Um recorte é cabelo se a maior parte dele for, e aí vai inteiro
 const g=[...Array(M.P.length).keys()],dono=x=>{while(g[x]!=x)x=g[x]=g[g[x]];return x};for(const{v}of M.tri){g[dono(v[0])]=dono(v[1]);g[dono(v[0])]=dono(v[2])}
 const conta={};for(const t of M.tri){t.r=dono(t.v[0]);const q=conta[t.r]??=[0,0];q[0]++;if(eFio(t.c,t.y))q[1]++}for(const t of M.tri){const q=conta[t.r],f=q[1]/q[0];t.fio=f>.6||f>.25&&t.cab>.3&&eFio(t.c,t.y)}
 // o pescoço é o corte de pele mais estreito entre o peito e o queixo
 let melhor=null;for(let y=m.no.Neck.P[1]-.02;y<H[1]+.02;y+=.002){const x=[],z=[];for(const t of M.tri)if(!t.fio&&parecida(t.c,M.pele,.06,3))for(const[a,b]of[[0,1],[1,2],[2,0]]){const p=M.P[t.v[a]],q=M.P[t.v[b]];if((p[1]-y)*(q[1]-y)<0){const s=(y-p[1])/(q[1]-p[1]),px=p[0]+(q[0]-p[0])*s;if(Math.abs(px)<.07){x.push(px);z.push(p[2]+(q[2]-p[2])*s)}}}
  if(x.length<8)continue;const l=Math.max(...x)-Math.min(...x),f=Math.max(...z)-Math.min(...z);if(l<.03||f<.03)continue;if(!melhor||l+f<melhor.l+melhor.f)melhor={y,l,f,x:(Math.max(...x)+Math.min(...x))/2,z:(Math.max(...z)+Math.min(...z))/2}}
 M.corte=melhor;
 // o que pode mudar de cor: 0 é o cabelo, e 1 e 2 são os dois primeiros tecidos da tabela
 const tinge=[[],[],[]];for(const t of M.tri){if(t.fio&&parecida(t.c,M.fios[0][0],.12,4)&&(M.fios.length<2||!parecida(t.c,M.fios[1][0],.05,1.9)))t.cor=0;else if(!t.fio&&t.cab<.5&&!parecida(t.c,M.pele,.03,1.5)){const k=linha.tecidos.findIndex(x=>t.y>(x.de??0)&&t.y<=(x.ate??9)&&parecida(t.c,x.cor,.045,2.8));if(k>=0&&k<2)t.cor=k+1}if(t.cor!=null)tinge[t.cor].push(brilho(t.c))}
 M.brilhos=tinge.map(v=>v.length?v.sort((a,b)=>a-b)[v.length>>1]:0);return M}

// separa o que fica acima ou abaixo do corte. O pescoço é cortado no meio dos triângulos, e o resto vai inteiro
function parte(M,queroCabeca){const c=M.corte,y=queroCabeca?c.y:c.y+SOBRA,fora=[],lado=queroCabeca?1:-1,pontos=i=>({p:M.P[i],n:M.N[i],t:M.T[i],i}),meio=(a,b,s)=>({cor:a.cor,p:a.p.map((v,k)=>v+(b.p[k]-v)*s),n:a.n.map((v,k)=>v+(b.n[k]-v)*s),t:a.t.map((v,k)=>v+(b.t[k]-v)*s),i:s<.5?a.i:b.i});
 for(const t of M.tri){const v=t.v.map(pontos).map(q=>({...q,cor:t.cor})),perto=v.every(q=>Math.hypot(q.p[0]-c.x,q.p[2]-c.z)<Math.max(c.l,c.f)*1.1)&&Math.abs(t.y-c.y)<.06;
  if(t.fio){if(queroCabeca)fora.push(v);continue}
  if(!perto){if((t.cab>.5||t.y>c.y+.05)==queroCabeca)fora.push(v);continue}
  const d=v.map(q=>(q.p[1]-y)*lado);if(d.every(x=>x>=0)){fora.push(v);continue}if(d.every(x=>x<=0))continue;
  const r=[];for(let k=0;k<3;k++){const a=v[k],b=v[(k+1)%3],x=d[k],z=d[(k+1)%3];if(x>=0)r.push(a);if(x*z<0)r.push(meio(a,b,x/(x-z)))}for(let k=1;k<r.length-1;k++)fora.push([r[0],r[k],r[k+1]])}
 return fora}

// ---------- ossos: cada um passa a apontar, em relação à carne, para o mesmo lado que o do modelo padrão
const unir=v=>{const n=Math.hypot(...v);return v.map(x=>x/n)},arco=(a,b)=>{a=unir(a);b=unir(b);return unir([a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0],1+a[0]*b[0]+a[1]*b[1]+a[2]*b[2]])};
const PONTA={UpperArm:'Forearm',Forearm:'Hand',Hand:'Fingers',Thigh:'Shin',Shin:'Foot',Foot:'Toe'},SEGUE={Fingers:'Hand',Thumb:'Hand',Toe:'Foot'};
const PAI={Hips:'Root',Spine:'Hips',Chest:'Spine',Neck:'Chest',Head:'Neck'};for(const l of['.L','.R'])Object.assign(PAI,{['Clavicle'+l]:'Chest',['UpperArm'+l]:'Clavicle'+l,['Forearm'+l]:'UpperArm'+l,['Hand'+l]:'Forearm'+l,['Fingers'+l]:'Hand'+l,['Thumb'+l]:'Hand'+l,['Thigh'+l]:'Hips',['Shin'+l]:'Thigh'+l,['Foot'+l]:'Shin'+l,['Toe'+l]:'Foot'+l});
const OSSOS=['Root',...Object.keys(PAI)];
const padrao=abrirModelo(PADRAO),altura=M=>{const y=M.tri.flatMap(t=>t.v.map(i=>M.P[i][1])).concat(M.chapeu?.cabelo.P.map(p=>p[1])??[]);return Math.max(...y)-Math.min(...y)},pe=M=>Math.min(...M.P.map(p=>p[1]));

function ajustar(M){const no=M.m.no,chao=pe(M),s=M.tipo.altura_do_pescoco/(M.corte.y-chao),metros=p=>[p[0]*s,(p[1]-chao)*s,p[2]*s],meio=metros([M.corte.x,M.corte.y,M.corte.z]),G={Root:{P:[0,0,0],Q:padrao.m.no.Root.Q}};
 for(const o of OSSOS){if(o=='Root')continue;const[n,l]=o.split('.'),base=SEGUE[n]??n,p=PONTA[base],lado=l?'.'+l:'';let Q=padrao.m.no[o].Q;
  if(p){const d=(m,a,b)=>sub(m.no[b+lado].P,m.no[a+lado].P);Q=mul(arco(d(padrao.m,base,p),d(M.m,base,p)),Q)}
  G[o]={P:o=='Head'?meio:o=='Hips'?[0,M.tipo.altura_do_quadril,metros(no[o].P)[2]]:o=='Neck'?[meio[0],meio[1]-PESCOCO,meio[2]-.005]:metros(no[o].P),Q}}
 // a cabeça cresce a partir do corte
 const sc=ALTURA/altura(M)*(M.linha.tamanho_da_cabeca??1),cabeca=p=>[p[0]-M.corte.x,p[1]-M.corte.y,p[2]-M.corte.z].map((v,k)=>meio[k]+v*sc);
 return{G,s,sc,metros,cabeca,meio}}

// O modelo é oco onde o cabelo encostava na roupa. Cada buraco é fechado com a cor da sua beirada
function tapar(M,tri){const k=q=>q.p.map(v=>v.toFixed(4)).join(),lados=new Map();for(const t of tri)for(let i=0;i<3;i++){const a=k(t[i]),b=k(t[(i+1)%3]);lados.set(a+'|'+b,[t[i],t[(i+1)%3]])}
 const segue=new Map();for(const[c,[a,b]]of lados){const[x,y]=c.split('|');if(x!=y&&!lados.has(y+'|'+x))(segue.get(x)??segue.set(x,[]).get(x)).push([a,b,y])}
 const novos=[];for(const[ini]of segue){const volta=[];let x=ini;while(segue.get(x)?.length){const[a,b,y]=segue.get(x).pop();volta.push([a,b]);x=y;if(x==ini)break}
  if(x!=ini||volta.length<3||volta.length>90)continue;const c=[0,1,2].map(j=>volta.reduce((s,[a])=>s+a.p[j],0)/volta.length);if(Math.hypot(c[0]-M.corte.x,c[2]-M.corte.z)<.03&&Math.abs(c[1]-M.corte.y)<.04)continue; // este é o corte do pescoço
  const certos=volta.map(([a])=>a).filter(a=>!M.fios.some(([cor,,luz])=>parecida(M.cor(...a.t),cor,.055,luz))),cor=certos.length?certos:volta.map(([a])=>a);
  for(const[a,b]of volta){const perto=cor.reduce((r,q)=>Math.hypot(...q.p.map((v,j)=>v-a.p[j]))<Math.hypot(...r.p.map((v,j)=>v-a.p[j]))?q:r);novos.push([b,a,{...a,p:c}].map(q=>({...q,t:perto.t})))}}
 return tri.concat(novos)}

// ---------- uma peça: leva o pescoço à medida padrão e refaz os pesos em volta do corte
function peca(M,A,cabeca){const c=M.corte,s=cabeca?A.sc:A.s,fator=[ANEL[0]*2/(c.l*s),ANEL[1]*2/(c.f*s)],id=o=>OSSOS.indexOf(o);
 const tri=parte(M,cabeca);return(cabeca?tri:tapar(M,tri)).flat().map(q=>{const p=(cabeca?A.cabeca:A.metros)(q.p),dy=(p[1]-A.meio[1])*(cabeca?1:-1),dentro=Math.hypot(p[0]-A.meio[0],p[2]-A.meio[2])<Math.max(c.l,c.f)*s*1.15,a=dentro?1-Math.min(1,Math.max(0,dy/VOLTA)):0;
  // o corpo entra por dentro da cabeça, então o dele é um pouco mais fino
  if(a)for(const[i,k]of[[0,0],[2,1]])p[i]=A.meio[i]+(p[i]-A.meio[i])*(1+(fator[k]*(cabeca?1.03:.97)-1)*a);
  if(cabeca){const solto=Math.min(1,Math.max(0,(A.meio[1]-.04-p[1])/.14)),t=Math.min(1,Math.max(0,dy/.05));return{p,n:q.n,t:q.t,cor:q.cor,j:[id('Head'),id('Neck'),id('Chest'),0],w:solto?[1-solto*.7,0,solto*.7,0]:[t,1-t,0,0]}}
  const w=M.W[q.i].map((v,k)=>[M.ossos[M.Jo[q.i][k]],v]),j=new Map();for(const[o,v]of w)if(v)j.set(o,(j.get(o)??0)+v*(1-a));if(a)j.set('Neck',(j.get('Neck')??0)+a);const l=[...j].sort((x,y)=>y[1]-x[1]).slice(0,4),soma4=l.reduce((r,x)=>r+x[1],0);while(l.length<4)l.push(['Root',0]);
  return{p,n:q.n,t:q.t,cor:q.cor,j:l.map(x=>id(x[0])),w:l.map(x=>x[1]/soma4)}})}
// pontos iguais não se repetem
function indexar(v){const u=new Map(),r=[],I=[];for(const q of v){const k=[...q.p,...q.n,...q.t,...q.j,...q.w,q.cor??9].map(x=>x.toFixed(4)).join();let i=u.get(k);if(i===undefined){u.set(k,i=r.length);r.push(q)}I.push(i)}return{r,I}}

function fazer(nome){const M=nome==PADRAO?padrao:abrirModelo(nome),A=ajustar(M),{G}=A,J={asset:{version:'2.0',generator:'fazer_pecas.mjs'},scene:0,scenes:[{nodes:[0]}],nodes:[],meshes:[],skins:[],materials:[{name:'pessoa',pbrMetallicRoughness:{baseColorTexture:{index:0},metallicFactor:0}}],textures:[{source:0}],images:[],accessors:[],bufferViews:[]},B=[];let fim=0;
 const por=(x,target)=>{J.bufferViews.push({buffer:0,byteOffset:fim,byteLength:x.length,...(target?{target}:{})});const c=Buffer.concat([x,Buffer.alloc((4-x.length%4)%4)]);B.push(c);fim+=c.length;return J.bufferViews.length-1};
 const acc=(v,type,ct=5126,target=34962,limites,normal)=>{const n={SCALAR:1,VEC2:2,VEC3:3,VEC4:4,MAT4:16}[type],f=v.flat(),a={bufferView:por(Buffer.from({5126:Float32Array,5125:Uint32Array,5121:Uint8Array}[ct].from(f).buffer),target),componentType:ct,count:f.length/n,type,...(normal?{normalized:true}:{})};if(limites)for(const[q,g]of[['min',Math.min],['max',Math.max]])a[q]=[0,1,2].map(c=>v.reduce((r,p)=>g(r,Math.fround(p[c])),q=='min'?1/0:-1/0));return J.accessors.push(a)-1};
 J.nodes.push({name:'pessoa',children:[1],extras:{pele:M.pele,tipo:M.linha.corpo,limites:M.tipo.limites,afasta_a_carga:Object.fromEntries(Object.entries(MEDIDAS).flatMap(([n,m])=>m.afasta_a_carga?[[n,m.afasta_a_carga]]:[])),brilhos:M.brilhos,tecidos:M.linha.tecidos.map(t=>t.nome).slice(0,2),...(M.chapeu?{chapeu:[...sub(A.cabeca(M.chapeu.assento),A.meio),M.chapeu.tamanho*A.sc]}:{})}},{name:'Rig',children:[2,3,4]},{name:'corpo',mesh:0,skin:0},{name:'cabeca',mesh:1,skin:0});const id=Object.fromEntries(OSSOS.map((o,i)=>[o,i+4]));
 for(const o of OSSOS){const p=G[PAI[o]],f=OSSOS.filter(x=>PAI[x]==o).map(x=>id[x]);J.nodes.push({name:o,translation:p?rot(inv(p.Q),sub(G[o].P,p.P)):G[o].P,rotation:p?mul(inv(p.Q),G[o].Q):G[o].Q,...(f.length?{children:f}:{})})}
 for(const cabeca of[false,true]){const{r,I}=indexar(peca(M,A,cabeca)),D=cabeca?[]:deslocamentos(MEDIDAS,{v:r,I,ossos:OSSOS,G,PONTA,origem:A.meio,preso:p=>Math.min(1,Math.max(0,1-(A.meio[1]-.05-p[1])/.06))});
  // só se guardam os pontos que se mexem
  const alvo=d=>{const i=d.flatMap((x,k)=>Math.hypot(...x)>1e-4?[k]:[]),v=i.map(k=>d[k]);const lim=[0,1,2].map(c=>[Math.min(0,...v.map(x=>x[c])),Math.max(0,...v.map(x=>x[c]))].map(Math.fround));return J.accessors.push({componentType:5126,count:d.length,type:'VEC3',min:lim.map(l=>l[0]),max:lim.map(l=>l[1]),sparse:{count:i.length,indices:{bufferView:por(Buffer.from(Uint32Array.from(i).buffer)),componentType:5125},values:{bufferView:por(Buffer.from(Float32Array.from(v.flat()).buffer))}}})-1},targets=D.map(d=>({POSITION:alvo(d.p),NORMAL:alvo(d.n)}));
  J.meshes.push({...(D.length?{extras:{targetNames:D.map(d=>d.nome)},weights:D.map(()=>0)}:{}),name:nome+(cabeca?'_cabeca':'_corpo'),primitives:[{attributes:{POSITION:acc(r.map(q=>q.p),'VEC3',5126,34962,true),NORMAL:acc(r.map(q=>q.n),'VEC3'),TEXCOORD_0:acc(r.map(q=>q.t),'VEC2'),JOINTS_0:acc(r.map(q=>q.j),'VEC4',5121),WEIGHTS_0:acc(r.map(q=>q.w),'VEC4'),COLOR_0:acc(r.map(q=>[0,1,2].map(k=>q.cor===k?255:0).concat(255)),'VEC4',5121,34962,false,true)},indices:acc(I,'SCALAR',5125,34963),material:0,...(D.length?{targets}:{})}]})}
 if(M.chapeu){const{P,N,C}=M.chapeu.cabelo,fio=M.tri.filter(t=>t.cor===0).sort((a,b)=>brilho(a.c)-brilho(b.c)),luz=C.map(c=>c[0]),lo=Math.min(...luz),hi=Math.max(...luz);
  const v=P.map((p,i)=>{const t=fio[Math.floor((.25+.5*(luz[i-i%3]-lo)/(hi-lo||1))*fio.length)];return{p:A.cabeca(p),n:N[i],t:[0,1].map(k=>t.v.reduce((s,a)=>s+M.T[a][k],0)/3)}});
  J.nodes.push({name:'sem_chapeu',mesh:2,skin:0});J.nodes[1].children.push(J.nodes.length-1);J.meshes.push({name:nome+'_sem_chapeu',primitives:[{attributes:{POSITION:acc(v.map(q=>q.p),'VEC3',5126,34962,true),NORMAL:acc(v.map(q=>q.n),'VEC3'),TEXCOORD_0:acc(v.map(q=>q.t),'VEC2'),JOINTS_0:acc(v.map(()=>[OSSOS.indexOf('Head'),0,0,0]),'VEC4',5121),WEIGHTS_0:acc(v.map(()=>[1,0,0,0]),'VEC4'),COLOR_0:acc(v.map(()=>[255,0,0,255]),'VEC4',5121,34962,false,true)},material:0}]})}
 J.skins.push({skeleton:id.Root,joints:OSSOS.map(o=>id[o]),inverseBindMatrices:acc(OSSOS.map(o=>{const q=inv(G[o].Q);return matriz(q,rot(q,G[o].P).map(v=>-v))}),'MAT4',5126,0)});
 // onde há pele, a quarta cor é cheia. Onde não há, não chega a zero, porque a Godot mexe nas cores do que é transparente
 const{w,h,rgb}=M.img,quarta=Buffer.alloc(w*h);let n=0;for(let i=0;i<w*h;i++){const e=parecida([rgb[i*3],rgb[i*3+1],rgb[i*3+2]],M.pele,.035,1.75);quarta[i]=e?255:64;n+=e}
 const passo=Math.max(1,w/IMAGEM|0),W=w/passo,H=h/passo,menor={w:W,h:H,rgb:Buffer.alloc(W*H*3),quarta:Buffer.alloc(W*H)};for(let y=0;y<H;y++)for(let x=0;x<W;x++){const s=[0,0,0,0];for(let b=0;b<passo;b++)for(let a=0;a<passo;a++){const i=(y*passo+b)*w+x*passo+a;for(let q=0;q<3;q++)s[q]+=rgb[i*3+q];s[3]+=quarta[i]}const n=passo*passo;for(let q=0;q<3;q++)menor.rgb[(y*W+x)*3+q]=s[q]/n+.5;menor.quarta[y*W+x]=s[3]/n}
 J.images.push({bufferView:por(fechar(menor)),mimeType:'image/png',name:nome});
 const saida=path.join(RAIZ,'vila_modelos/pessoas',nome+'.glb'),tam=gravar(saida,J,B);console.log(nome.padEnd(22),(tam/1e6).toFixed(2)+' MB, pele',M.pele.join(' '))}

const pedidos=process.argv.slice(2);for(const n of pedidos.length?pedidos:Object.keys(MODELOS)){fazer(n);execFileSync(process.execPath,[path.join(RAIZ,'vila_modelos/ferramentas/animar_de_fora.mjs'),'pessoas/'+n,CORPOS[MODELOS[n].corpo].postura])}
