// Lê um movimento dos pacotes da Kalungis, do Fab, com os nomes de osso do pacote do Quaternius, para o resto do código não notar a diferença.
// É o esqueleto UE5 Mannequin: os mesmos nomes, com 5 ossos na coluna em vez de 3. Cada osso do modelo segue um só, e ficam os que estão no mesmo lugar do corpo.
// Um arquivo por movimento, em _Arquivo, só para leitura. O giro da raiz não entra: quem vira a pessoa é o jogo.
import path from 'node:path';
import { PACOTES, ler } from './animacoes_prontas.mjs';
const NOMES = { spine_02: 'coluna_baixa', spine_03: 'spine_02', spine_04: 'coluna_alta', spine_05: 'spine_03', head: 'Head' };
const trocar = n => NOMES[n] ?? n;

// nome: o do arquivo, sem .glb
export function kalungis(nome) {
	const m = ler(path.join(PACOTES.kalungis, nome + '.glb'));
	m.no = Object.fromEntries(Object.entries(m.no).map(([n, x]) => [trocar(n), x]));
	for (const n of m.j.nodes)
		if (n.name)
			n.name = trocar(n.name);
	m.j.animations[0].name = nome;
	return m;
}
