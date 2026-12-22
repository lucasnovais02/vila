@echo off
rem Clique duplo: roda todos os testes, sem tocar no progresso, e grava o resultado em _Docs\fotos\resultado.txt
cd /d "%~dp0.."
if not exist "_Docs\fotos" mkdir "_Docs\fotos"
echo Rodando os testes. Leva uns tres minutos...
node testes\rodar.mjs > "_Docs\fotos\resultado.txt"
start "" notepad "_Docs\fotos\resultado.txt"
