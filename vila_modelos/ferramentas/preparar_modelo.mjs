// Primeiro passo, só para quem precisa: faz uma versão nossa de um modelo, que o fazer_pecas.mjs consiga cortar.
// O original só é lido. A versão vai para a pasta 03 da biblioteca, que é nossa, e entra em tabelas/modelos.json.
// Uso, a partir da raiz do projeto: node vila_modelos/ferramentas/preparar_modelo.mjs fazendeiro
// Cada versão é uma linha em tabelas/preparados.json.
import fs from 'node:fs';
import path from 'node:path';
import { BIBLIOTECA, tabela } from './tabelas.mjs';
import { adaptarHomem } from './adaptar_homem.mjs';
import { darEsqueleto } from './dar_esqueleto.mjs';
const VERSOES = tabela('preparados');
const v = VERSOES[process.argv[2]];
if (!v)
	throw Error('versões: ' + Object.keys(VERSOES).join(', '));
const original = path.join(BIBLIOTECA, v.arquivo);
const destino = path.join(BIBLIOTECA, v.destino);
const pronto = v.homem ? adaptarHomem(original, { ...v.homem, cabeca: tabela('chapeus')[v.chapeu].cabeca }) : darEsqueleto(original, path.join(BIBLIOTECA, v.esqueleto_de), v.saia);
fs.mkdirSync(path.dirname(destino), { recursive: true });
fs.copyFileSync(pronto, destino);
console.log(v.destino);
