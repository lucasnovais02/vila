// Lê uma animação do Mixamo e a entrega com os nomes de osso do pacote do Quaternius, para o resto do código não notar a diferença.
// Os .fbx ficam em _Arquivo e só são lidos. Converter um demora, então o resultado é guardado na pasta temporária.
import fs from 'node:fs';import os from 'node:os';import path from 'node:path';import{spawnSync}from'node:child_process';
import{RAIZ,ler}from'./animacoes_prontas.mjs';

const PASTA=path.join(RAIZ,'_Arquivo/Biblioteca de animacoes/00 - Mixamo'),GUARDADOS=path.join(os.tmpdir(),'vila_mixamo'),GODOT=process.env.GODOT||'C:/Godot_v4.8/Godot_v4.8-stable_win64_console.exe';
const lado=(m,q)=>({[m+'Shoulder']:'clavicle_'+q,[m+'Arm']:'upperarm_'+q,[m+'ForeArm']:'lowerarm_'+q,[m+'Hand']:'hand_'+q,[m+'HandMiddle1']:'middle_01_'+q,[m+'UpLeg']:'thigh_'+q,[m+'Leg']:'calf_'+q,[m+'Foot']:'foot_'+q,[m+'ToeBase']:'ball_'+q});
const NOMES={Hips:'pelvis',Spine:'spine_01',Spine1:'spine_02',Spine2:'spine_03',Neck:'neck_01',Head:'Head',...lado('Left','l'),...lado('Right','r')};
const trocar=n=>NOMES[(n??'').replace('mixamorig_','')]??n;

// nome: o do arquivo, sem .fbx, com a subpasta se houver
export function mixamo(nome){const fbx=path.join(PASTA,nome+'.fbx'),glb=path.join(GUARDADOS,nome.replaceAll('/',' - ')+'.glb');
 if(!fs.existsSync(glb)||fs.statSync(glb).mtimeMs<fs.statSync(fbx).mtimeMs){fs.mkdirSync(GUARDADOS,{recursive:true});fs.writeFileSync(path.join(GUARDADOS,'project.godot'),'config_version=5\n');fs.copyFileSync(path.join(RAIZ,'vila_modelos/ferramentas/fbx_para_glb.gd'),path.join(GUARDADOS,'converter.gd'));
  spawnSync(GODOT,['--headless','--path',GUARDADOS,'-s','converter.gd','--',fbx,glb],{timeout:60000});if(!fs.existsSync(glb))throw Error('não consegui converter '+fbx)}
 const m=ler(glb);m.no=Object.fromEntries(Object.entries(m.no).map(([n,x])=>[trocar(n),x]));for(const n of m.j.nodes)if(n.name)n.name=trocar(n.name);return m}
