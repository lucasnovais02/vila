// Lê as tabelas de vila_modelos/tabelas/, onde está tudo o que muda de um modelo para outro. Ver _Docs/estrutura.md
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
export const RAIZ = path.join(path.dirname(fileURLToPath(import.meta.url)), '../..');
export const BIBLIOTECA = path.join(RAIZ, '_Arquivo/Biblioteca de modelos personagens');
// Uma linha com "como" é igual à do nome que está ali, e só diz o que muda. É a mesma regra do tabela.gd
const herdar = (linhas, linha) => {
	if (!linha?.como)
		return linha;
	const { como, ...muda } = linha;
	return { ...herdar(linhas, linhas[como]), ...muda };
};
const ler = nome => JSON.parse(fs.readFileSync(path.join(RAIZ, 'vila_modelos/tabelas', nome + '.json'), 'utf8'));
// a linha e aquelas de quem ela vem pelo "como", da mais antiga à mais nova
export const linhagem = (nome, linha) => {
	const linhas = ler(nome);
	const de = [linha];
	while (linhas[de[0]].como)
		de.unshift(linhas[de[0]].como);
	return de;
};
export const tabela = nome => {
	const linhas = ler(nome);
	return Object.fromEntries(Object.entries(linhas).map(([n, linha]) => [n, herdar(linhas, linha)]));
};
