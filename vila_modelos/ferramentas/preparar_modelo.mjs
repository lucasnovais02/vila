// Primeiro passo, só para quem precisa: faz uma versão nossa de um modelo, que o fazer_pecas.mjs consiga cortar.
// O original só é lido. A versão vai para a pasta 03 da biblioteca, que é nossa, e entra em tabelas/modelos.json.
// Uso, a partir da raiz do projeto: node vila_modelos/ferramentas/preparar_modelo.mjs fazendeiro
// Cada versão é uma linha em tabelas/preparados.json.
import fs from 'node:fs';
import path from 'node:path';
import { BIBLIOTECA, RAIZ, tabela } from './tabelas.mjs';
import { acabarPintura } from './acabar_pintura.mjs';
import { acertarPele } from './acertar_pele.mjs';
import { adaptarHomem } from './adaptar_homem.mjs';
import { arrumarMalha } from './arrumar_malha.mjs';
import { darEsqueleto } from './dar_esqueleto.mjs';
import { pintarComDesenho } from './pintar_com_desenho.mjs';
import { pintarDetalhes } from './pintar_detalhes.mjs';
import { pintarFaixas } from './pintar_faixas.mjs';
import { pintarSombras } from './pintar_sombras.mjs';
const VERSOES = tabela('preparados');
const v = VERSOES[process.argv[2]];
if (!v)
	throw Error('versões: ' + Object.keys(VERSOES).join(', '));
const original = path.join(BIBLIOTECA, v.arquivo);
const destino = path.join(BIBLIOTECA, v.destino);
const pronto = v.homem ? adaptarHomem(original, { ...v.homem, cabeca: tabela('chapeus')[v.chapeu].cabeca }) : darEsqueleto(v.juntas ? arrumarMalha(original, v.triangulos, v.base, v.topo, v.margem) : original, path.join(BIBLIOTECA, v.esqueleto_de), v);
if (v.desenhos)
	pintarComDesenho(pronto, path.join(RAIZ, v.desenhos));
if (v.faixas)
	pintarFaixas(pronto, v.faixas, v.destino);
if (v.detalhes)
	pintarDetalhes(pronto, v.detalhes, v.destino);
if (v.sombra)
	pintarSombras(pronto, v.sombra, v.destino);
if (v.acerto)
	acertarPele(pronto, v.acerto, v.destino);
if (v.juntas)
	acabarPintura(pronto, v.pele, v.destino);
fs.mkdirSync(path.dirname(destino), { recursive: true });
fs.copyFileSync(pronto, destino);
console.log(v.destino);
