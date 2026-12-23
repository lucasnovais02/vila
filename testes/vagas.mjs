// Quantas Godot de teste rodam ao mesmo tempo no computador inteiro: todos os "rodar.mjs", de qualquer pasta, dividem as mesmas vagas.
// Uma vaga é um pipe do Windows com nome: só um processo por vez consegue abrir, e ela se solta sozinha se ele morrer.
import net from 'node:net';
import os from 'node:os';

// Medido em 22/12/2026, com 16 linhas de processador: cada Godot, com LINHAS_POR_GODOT, usa 1,4. Metade das linhas em vagas dá uns 70% do processador
export const VAGAS = Math.max(1, Math.floor(os.availableParallelism() / 2));
// Sem limite, a Godot abre uma linha de trabalho por linha do processador, e elas só se atrapalham: o teste 14 gastava 27 s de processador, e com 3 gasta 11, em menos tempo
export const LINHAS_POR_GODOT = 3;
const NUMEROS = Array.from({ length: VAGAS }, (_, i) => `vaga_${i + 1}`);
const TENTAR_DE_NOVO = 50; // ms

function abrir(nome) {
	return new Promise(pronto => {
		const vaga = net.createServer(visita => visita.destroy());
		vaga.once('error', erro => {
			if (erro.code != 'EADDRINUSE' && erro.code != 'EACCES')
				throw erro;
			pronto(null);
		});
		vaga.listen(`\\\\.\\pipe\\vila_testes_${nome}`, () => pronto(() => new Promise(solta => vaga.close(solta))));
	});
}

async function esperar(nomes) {
	for (;;) {
		for (const nome of nomes) {
			const soltar = await abrir(nome);
			if (soltar)
				return soltar;
		}
		await new Promise(depois => setTimeout(depois, TENTAR_DE_NOVO));
	}
}

// Espera uma vaga e devolve a função que a solta. O tempo do teste só conta depois disto.
// Só quem está com a vez procura vaga: senão um "tudo" pega de volta a que acabou de soltar, e os outros esperam até ele acabar
export async function pegarVaga() {
	const passarAVez = await esperar(['vez']);
	const soltar = await esperar(NUMEROS);
	await passarAVez();
	return soltar;
}

// Para o "medir": segura as vagas livres, para ninguém começar depois dele, e diz quantas já estavam ocupadas. Soltam-se quando o processo acaba
export async function pegarTodas() {
	let ocupadas = 0;
	for (const nome of NUMEROS)
		if (!await abrir(nome))
			ocupadas++;
	return ocupadas;
}
