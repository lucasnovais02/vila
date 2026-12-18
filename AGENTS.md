# Instruções para assistentes de IA

Este projeto é a Vila, um jogo voxel na Godot 4.8. Este arquivo é para o Codex, o Copilot, o Antigravity e outros. O Claude Code usa o `.claude/CLAUDE.md`.

**Antes de qualquer tarefa, leia `_Docs/CLAUDE.md`.** As regras de lá valem para você também, inclusive a seção "Nunca". Este arquivo só acrescenta o que é diferente.

## O seu papel

Você faz tarefas simples, uma por vez, que o dono delegar. Responda a ele em português simples, porque ele não é programador.

- Faça só o que foi pedido. Não aproveite para melhorar outras partes.
- Não faça commit, push, pull request, merge nem branch.
- Não altere nem apague nada em `_Outros/` e em `dados/mundo.json`.
- Não edite arquivos `.glb`.
- Não instale nada e não baixe nada.

## Pare e devolva ao dono se

- a tarefa exigir mudar arquivos que ela não cita
- um teste falhar e a causa não for a sua mudança
- a mesma correção falhar duas vezes
- algo estiver ambíguo

Diga o que encontrou. Ele passa para o Claude Code.

## Ao terminar

1. Se mudou algo além de texto, rode `node testes/rodar.mjs`. Todos precisam passar.
2. Em `_Docs/pendencias.md`, passe a tarefa para "Conferir no PC", com o que testar.
3. Diga ao dono, em poucas linhas, quais arquivos mudaram e o resultado dos testes.
