// Lê as tabelas de vila_modelos/tabelas/, onde está tudo o que muda de um modelo para outro. Ver _Docs/estrutura.md
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
export const RAIZ = path.join(path.dirname(fileURLToPath(import.meta.url)), '../..');
export const BIBLIOTECA = path.join(RAIZ, '_Arquivo/Biblioteca de modelos personagens');
export const tabela = nome => JSON.parse(fs.readFileSync(path.join(RAIZ, 'vila_modelos/tabelas', nome + '.json'), 'utf8'));
