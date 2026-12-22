// Cria um jogo novo com a base do Vila: corpo, movimentos, mãos, luta, ordens, Modo Editor e salvamento. Não leva o mapa, as pessoas nem as falas.
// Uso, a partir da raiz do projeto:  node novo_jogo/criar.mjs "C:/caminho/do jogo novo" "Nome do jogo"
// A pasta tem de não existir ou estar vazia. O que vai junto está em base.json.
import fs from 'node:fs';import path from 'node:path';import{fileURLToPath}from'node:url';
const AQUI=path.dirname(fileURLToPath(import.meta.url)),RAIZ=path.join(AQUI,'..');
const[destino,nome]=process.argv.slice(2);
const parar=motivo=>{console.log(motivo);process.exit(1)};
if(!destino||!nome)parar('Faltou a pasta ou o nome. Ver o começo deste arquivo.');
if(fs.existsSync(destino)&&fs.readdirSync(destino).length)parar('A pasta já tem coisas dentro: '+destino);
const base=JSON.parse(fs.readFileSync(path.join(AQUI,'base.json'),'utf8'));
const levados=new Set();

// uma cena ou um script leva junto o que cita. O .import e o .uid guardam como a Godot lê o arquivo
function levar(arquivo){
 if(levados.has(arquivo)||fs.existsSync(path.join(AQUI,'comeco',arquivo)))return;
 const de=path.join(RAIZ,arquivo);if(!fs.existsSync(de))parar('Não existe: '+arquivo);
 levados.add(arquivo);
 for(const fim of['','.import','.uid'])if(fs.existsSync(de+fim)){const para=path.join(destino,arquivo+fim);fs.mkdirSync(path.dirname(para),{recursive:true});fs.copyFileSync(de+fim,para)}
 if(/\.(tscn|tres)$/.test(arquivo))for(const[,citado]of fs.readFileSync(de,'utf8').matchAll(/path="res:\/\/([^"]+)"/g))levar(citado)}

for(const pasta of base.pastas)for(const a of fs.readdirSync(path.join(RAIZ,pasta),{recursive:true,withFileTypes:true})){
 const arquivo=path.relative(RAIZ,path.join(a.parentPath,a.name)).replaceAll('\\','/');
 if(a.isFile()&&!/\.(import|uid)$/.test(arquivo))levar(arquivo)}
base.arquivos.forEach(levar);

// a cena principal é a mesma, sem o que só o Vila tem
let cena=fs.readFileSync(path.join(RAIZ,'cenas/principal.tscn'),'utf8').replaceAll('\r','');
for(const[de,para]of Object.entries(base.troca_na_cena_principal)){if(!cena.includes(de))parar('A cena principal não usa mais '+de);cena=cena.replaceAll(de,para)}
for(const no of base.tira_da_cena_principal){
 const antes=cena;cena=cena.replace(new RegExp(`\\[node name="${no}"[\\s\\S]*?(?=\\n\\[)\\n`),'').replace(new RegExp(`\\[connection [^\\]]*/${no}"[^\\]]*\\]\\n`,'g'),'').replace(new RegExp(`, NodePath\\("[^"]*/${no}"\\)`,'g'),'');
 if(cena==antes)parar('A cena principal não tem mais '+no)}
for(const[linha,,id]of cena.matchAll(/\[ext_resource ([^\]]*)id="([^"]+)"\]\n/g))if(!cena.includes(`ExtResource("${id}")`))cena=cena.replace(linha,'');
fs.mkdirSync(path.join(destino,'cenas'),{recursive:true});fs.writeFileSync(path.join(destino,'cenas/principal.tscn'),cena);
for(const[,citado]of cena.matchAll(/path="res:\/\/([^"]+)"/g))levar(citado);

fs.cpSync(path.join(AQUI,'comeco'),destino,{recursive:true});
const projeto=path.join(destino,'project.godot');
fs.writeFileSync(projeto,fs.readFileSync(projeto,'utf8').replace(/config\/name="[^"]*"/,`config/name="${nome.replaceAll('"','')}"`));
console.log(`${nome}: ${levados.size} arquivos da base em ${destino}. Abrir a pasta na Godot.`);
