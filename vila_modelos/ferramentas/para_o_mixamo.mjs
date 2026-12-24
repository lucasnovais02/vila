// Um corpo nosso em OBJ com a pintura, para enviar ao Mixamo e ver os movimentos nele. Sem o nosso esqueleto: o Mixamo monta o dele.
// Uso: node vila_modelos/ferramentas/para_o_mixamo.mjs homem_p12
// Sai em _Copias/para_o_mixamo/NOME.zip. O arquivo de onde vem é o "arquivo" do modelos.json.
import { execFileSync } from 'node:child_process';
import fs from 'node:fs';
import path from 'node:path';
import { ler } from './animacoes_prontas.mjs';
import { BIBLIOTECA, RAIZ, tabela } from './tabelas.mjs';

const CENTIMETROS = 180; // o modelo tem altura 1
const nome = process.argv[2];
const linha = tabela('modelos')[nome];
if (!linha)
	throw new Error(`"${nome}" não está em modelos.json`);
const arq = path.join(BIBLIOTECA, linha.arquivo);
const { j: J, dados } = ler(arq);
const { attributes: A, indices } = J.meshes[0].primitives[0];
const [P, N, T, I] = [A.POSITION, A.NORMAL, A.TEXCOORD_0, indices].map(dados);
const numero = v => +v.toFixed(5);

// na emenda da pintura, o mesmo ponto aparece várias vezes. Juntos, a pele fica inteira, e o Mixamo não a rasga
const lugares = new Map();
const pontos = [];
const dono = Array.from({ length: P.length / 3 }, (_, i) => {
	const p = [0, 1, 2].map(k => numero(P[i * 3 + k] * CENTIMETROS));
	const chave = p.join(' ');
	if (!lugares.has(chave))
		lugares.set(chave, pontos.push(chave));
	return lugares.get(chave);
});
const linhas = [`mtllib ${nome}.mtl`, `o ${nome}`, ...pontos.map(p => 'v ' + p)];
for (let i = 0; i < T.length; i += 2)
	linhas.push(`vt ${numero(T[i])} ${numero(1 - T[i + 1])}`);
for (let i = 0; i < N.length; i += 3)
	linhas.push(`vn ${[0, 1, 2].map(k => numero(N[i + k])).join(' ')}`);
linhas.push('usemtl pele');
let semArea = 0;
for (let i = 0; i < I.length; i += 3) {
	const v = [I[i], I[i + 1], I[i + 2]];
	if (new Set(v.map(k => dono[k])).size < 3)
		semArea++;
	else
		linhas.push('f ' + v.map(k => `${dono[k]}/${k + 1}/${k + 1}`).join(' '));
}

const pasta = path.join(RAIZ, '_Copias/para_o_mixamo');
fs.mkdirSync(pasta, { recursive: true });
const vista = J.bufferViews[J.images[0].bufferView];
const bruto = fs.readFileSync(arq);
const pintura = 28 + bruto.readUInt32LE(12) + (vista.byteOffset ?? 0);
const arquivos = {
	[`${nome}.obj`]: linhas.join('\n') + '\n',
	[`${nome}.mtl`]: `newmtl pele\nKd 1 1 1\nmap_Kd ${nome}.png\n`,
	[`${nome}.png`]: bruto.subarray(pintura, pintura + vista.byteLength),
};
for (const [n, conteudo] of Object.entries(arquivos))
	fs.writeFileSync(path.join(pasta, n), conteudo);
const zip = path.join(pasta, nome + '.zip');
execFileSync('powershell', ['-NoProfile', '-Command', `Compress-Archive -Force -LiteralPath ${Object.keys(arquivos).map(n => `'${path.join(pasta, n)}'`).join(',')} -DestinationPath '${zip}'`]);
console.log(`${path.relative(RAIZ, zip)}: ${pontos.length} pontos, ${I.length / 3 - semArea} triângulos (${semArea} sem área fora), ${Math.round(fs.statSync(zip).size / 1024)} KB`);
