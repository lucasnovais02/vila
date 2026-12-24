// Roda os testes do jogo em uma cópia do projeto, sem tocar no mapa nem no progresso do dono.
// Uso, a partir da raiz do projeto:
//   node testes/rodar.mjs tudo       todos os testes, vários ao mesmo tempo. É o jeito de conferir a suíte inteira. Ver testes/tudo.mjs
//   node testes/rodar.mjs            todos os testes, um depois do outro
//   node testes/rodar.mjs 03         só os que começam com 03
//   node testes/rodar.mjs 0          só os de 01 a 09. Com 0, 1 e 2 ao mesmo tempo, cada parte usa a sua cópia
//   node testes/rodar.mjs fotos      tira as fotos, em _Docs/fotos. Com números no fim, só essas
//   node testes/rodar.mjs medir      mede o peso do jogo com muita gente
//   node testes/rodar.mjs filmar npc26   joga com a pessoa e guarda cada movimento em uma tira de quadros, em _Docs/fotos
//   node testes/rodar.mjs filmar npc26 devagar bracos   o mesmo em câmera lenta, com o triplo dos quadros, e só as cenas que começam com esse nome
//   node testes/rodar.mjs estudio npc31 npc33   as duas no estúdio, em 12 poses e 4 ângulos, com os defeitos da pele contados. Também: amplitude, piores e vivo. Ver testes/estudio.gd
//   node testes/rodar.mjs mao npc54 punho         a mão de perto, em 8 ângulos, em cada pegada pedida. Ver testes/mao.gd
//   node testes/rodar.mjs percurso npc39     passa por todas as estações da área de testes, filma e diz o que falhou. Com "Cerca" no fim, só ela. Ver testes/percurso.gd
//   node testes/rodar.mjs novo_jogo         cria um jogo novo só com a base e joga nele. Ver novo_jogo/criar.mjs
//   node testes/rodar.mjs encaixar npc34 npc39   acha como cada corpo segura cada objeto de mão, e grava em dados/encaixes.json. Ver testes/encaixar.gd
//   node testes/rodar.mjs movimento npc39 pular_cerca   o raio-x de um movimento: velocidade, apoios, emendas e avisos. Ver _Docs/movimento_novo.md
//   node testes/rodar.mjs relato            os relatos da tecla 9 que estão em _Docs/relatos
//   node testes/rodar.mjs relato 2026-12-21_20-32-10   refaz um deles, visto de quatro lados. Com npc31 no fim, foca nela; com "inteiro", usa os 6 segundos
//   node testes/rodar.mjs cena _Docs/fotos/cenas/x.json   joga uma cena escrita em um arquivo curto, mede e fotografa. No lugar do arquivo, relato=NOME joga de novo um relato da tecla 9. Ver testes/cena.gd
//   node testes/rodar.mjs vigiar npc34 npc39   joga sozinho com cada uma, ao acaso, e anota o que passa dos limites. Ver testes/vigiar.gd
//   node testes/rodar.mjs aprovar npc34     guarda as fotos de quem o dono aprovou. "aprovar comparar" mostra o que mudou desde então, e "aprovar gosto" refaz _Docs/gosto.png. Ver testes/aprovar.gd
// Se a Godot estiver em outro lugar, informar na variável de ambiente GODOT.
import fs from 'node:fs';import os from 'node:os';import path from 'node:path';import{spawnSync}from'node:child_process';import{fileURLToPath}from'node:url';import{rodarTudo}from'./tudo.mjs';import{LINHAS_POR_GODOT,pegarTodas,pegarVaga}from'./vagas.mjs';
const RAIZ=path.join(path.dirname(fileURLToPath(import.meta.url)),'..');
const GODOT=process.env.GODOT||'C:/Godot_v4.8/Godot_v4.8-stable_win64_console.exe';
const filtro=process.argv[2]??'',fotos=filtro=='fotos',solto=['fotos','medir','filmar','estudio','mao','relato','vigiar','aprovar','percurso','novo_jogo','encaixar','movimento','cena'].includes(filtro),novoJogo=filtro=='novo_jogo',janela=solto&&!['vigiar','novo_jogo','encaixar','movimento','cena'].includes(filtro); // os soltos usam o mapa do dono
// O nome da pasta do projeto entra na cópia e no progresso: duas pastas do mesmo projeto (git worktree) testam ao mesmo tempo sem uma apagar a da outra
const PARTE='_'+path.basename(path.resolve(RAIZ))+(/^\d$/.test(filtro)?'_'+filtro:''),COPIA=path.join(os.tmpdir(),'vila_testes'+PARTE),FOTOS=path.join(RAIZ,'_Docs/fotos');

const LIMITE=filtro=='vigiar'?1_800_000:240_000; // ms por teste
// Todos dividem as vagas do computador e dão a vez a quem o está usando: a prioridade passa para as Godot abertas daqui. O "medir" é a exceção: quer a máquina só para ele
if(filtro=='medir'){const outros=await pegarTodas();if(outros)console.log('AVISO: há '+outros+' Godot de teste rodando agora, e as medidas podem sair piores. Repetir quando acabarem')}
else os.setPriority(os.constants.priority.PRIORITY_BELOW_NORMAL);
const godot=async(pasta,...args)=>{const soltar=filtro=='medir'?null:await pegarVaga(),t0=Date.now(),r=spawnSync(GODOT,['--path',pasta,...args],{encoding:'utf8',timeout:LIMITE,maxBuffer:1<<26}),ms=Date.now()-t0;await soltar?.();return{saida:(r.stdout??'')+(r.stderr??''),estourou:r.error?.code=='ETIMEDOUT',ms}};
// O aviso da Jolt aparece só porque o teste roda mais rápido que o tempo real. O do progresso posto de lado, o teste 10 provoca de propósito.
const problemas=t=>t.split('\n').filter(l=>/^(FALHA|ERROR|SCRIPT ERROR|WARNING)/.test(l)&&!l.includes('Jolt Physics job system')&&!l.includes('O progresso salvo não pôde ser lido'));

if(filtro=='relato'&&!process.argv[3]){const r=path.join(RAIZ,'_Docs/relatos');for(const p of fs.existsSync(r)?fs.readdirSync(r):[]){const d=JSON.parse(fs.readFileSync(path.join(r,p,'relato.json'),'utf8'));console.log(`${p}  ${d.tipos[d.centro]}  ${d.frase||'(sem frase)'}`)}process.exit(0)}
const limitar=pasta=>fs.appendFileSync(path.join(pasta,'project.godot'),'\n[threading]\n\nworker_pool/max_threads='+LINHAS_POR_GODOT+'\n');
// Copia o projeto para a pasta, com outro nome de jogo, para o progresso salvo ficar em outro lugar, e com as tabelas de verdade, para conferir se todas as pessoas do jogo podem ser criadas
const copiar=(pasta,sufixo='',fora=[])=>{for(const p of['.godot','cenas','dados','scripts','shaders','testes','vila_modelos','visitantes','icon.svg','icon.svg.import'].filter(p=>!fora.includes(p)))if(fs.existsSync(path.join(RAIZ,p)))fs.cpSync(path.join(RAIZ,p),path.join(pasta,p),{recursive:true});
 fs.writeFileSync(path.join(pasta,'project.godot'),fs.readFileSync(path.join(RAIZ,'project.godot'),'utf8').replace(/config\/name="[^"]*"/,'config/name="Vila testes'+PARTE+sufixo+'"'));
 fs.cpSync(path.join(RAIZ,'dados'),path.join(pasta,'dados_do_jogo'),{recursive:true});if(!janela)limitar(pasta)};
const importar=async pasta=>{const maus=problemas((await godot(pasta,'--headless','--import')).saida);if(maus.length){console.log('Erro ao importar o projeto:\n'+maus.join('\n'));process.exit(1)}};
// Diz se o teste passou, e mostra o resultado e as medidas se ele falhou ou se foi pedido
const julgar=(nome,saida,estourou,ms,mostrar=false)=>{
 const maus=problemas(saida),fim=/^FIM (\d+)/m.exec(saida),ok=!!fim&&!maus.length&&!estourou,quantas=Number(fim?.[1]??0);
 if(!ok||mostrar)console.log(`${ok?'PASSOU':'FALHOU'}  ${nome.padEnd(24)} ${quantas} conferências, ${(ms/1000).toFixed(0)} s`);
 return{ok,quantas,detalhes:()=>{for(const l of saida.split('\n'))if(l.startsWith('MEDIDA'))console.log('        '+l);
  if(!ok)console.log([...new Set(maus)].slice(0,12).map(l=>'        '+l).join('\n')+(estourou?'\n        passou do tempo':!fim?'\n        parou antes do fim':''))}}};

if(filtro=='tudo')process.exit(await rodarTudo({raiz:RAIZ,base:COPIA,godot:GODOT,limite:LIMITE,copiar,importar,julgar})?1:0);
fs.rmSync(COPIA,{recursive:true,force:true});fs.mkdirSync(COPIA,{recursive:true});
if(novoJogo){const r=spawnSync('node',[path.join(RAIZ,'novo_jogo/criar.mjs'),COPIA,'Vila testes'],{encoding:'utf8'});console.log(r.stdout.trim());if(r.status)process.exit(1);fs.mkdirSync(path.join(COPIA,'testes'));for(const a of['base.gd','novo_jogo.gd'])fs.copyFileSync(path.join(RAIZ,'testes',a),path.join(COPIA,'testes',a));limitar(COPIA)}
else copiar(COPIA);
await importar(COPIA);

const arquivos=fs.readdirSync(path.join(RAIZ,'testes')).filter(f=>solto?f==filtro+'.gd':/^\d\d_.*\.gd$/.test(f)&&f.startsWith(filtro)).sort();
if(!arquivos.length){console.log('Nenhum teste começa com '+filtro);process.exit(1)}
if(solto)fs.mkdirSync(FOTOS,{recursive:true});
if(filtro=='vigiar')fs.rmSync(path.join(FOTOS,'vigia'),{recursive:true,force:true});
if(fotos&&!process.argv[3]){fs.rmSync(FOTOS,{recursive:true,force:true});fs.mkdirSync(FOTOS,{recursive:true})}
let ruins=0;
const pedidos=process.argv.slice(3).map(p=>filtro=='cena'&&p.endsWith('.json')?path.resolve(p):p);
for(const a of arquivos){
 // mapa e tabelas próprios, para o teste não depender do que o dono arrumou
 if(!solto)fs.cpSync(path.join(RAIZ,'testes/dados'),path.join(COPIA,'dados'),{recursive:true});
 const{saida,estourou,ms}=await godot(COPIA,...(janela?[]:['--headless','--fixed-fps','60']),'-s','res://testes/'+a,'--',FOTOS,...pedidos);
 const{ok,detalhes}=julgar(a,saida,estourou,ms,arquivos.length==1);if(!ok)ruins++;
 if(filtro=='encaixar'&&ok){const f=path.join(RAIZ,'dados/encaixes.json'),t=JSON.parse(fs.readFileSync(f,'utf8'));for(const l of saida.split('\n'))if(l.startsWith('ENCAIXE '))Object.assign(t,JSON.parse(l.slice(8)));fs.writeFileSync(f,'{\n'+Object.keys(t).sort().map(c=>`\t"${c}": {\n`+Object.entries(t[c]).map(([o,e])=>`\t\t"${o}": `+JSON.stringify(e)).join(',\n')+'\n\t}').join(',\n')+'\n}\n')}
 for(const l of saida.split('\n'))if(l.startsWith('VIGIA '))fs.writeFileSync(path.join(RAIZ,'testes/vigia_antes.json'),JSON.stringify(JSON.parse(l.slice(6)),null,'\t')+'\n');
 detalhes()}
// a cena deixa um relato pronto: as fotos são dele
if(filtro=='cena'&&!ruins)process.exit(spawnSync('node',[fileURLToPath(import.meta.url),'relato','../fotos/cenas/'+path.basename(pedidos[0].replace('relato=',''),'.json'),'inteiro','colisoes'],{stdio:'inherit'}).status);
console.log(ruins?`\n${ruins} com problema`:fotos?'\nFotos em _Docs/fotos':`Tudo certo, ${arquivos.length} teste(s)`);process.exit(ruins?1:0);
