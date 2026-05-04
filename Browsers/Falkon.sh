#!/bin/bash

set -e
DRY_RUN=0

for arg in "$@"; do
    if [[ "$arg" == "--dry-run" ]]; then
        DRY_RUN=1
        echo -e "\n⚠️  [MODO DRY-RUN] Simulando instalação do Falkon...\n"
    fi
done

execute() {
    if [[ "$DRY_RUN" -eq 1 ]]; then
        echo "  [DRY-RUN] Executaria: $*"
    else
        "$@"
    fi
}

echo "========================================="
echo " Instalando Falkon Browser (Repositório) "
echo "========================================="

echo "-> Atualizando índices de pacotes..."
execute sudo apt update

echo "-> Instalando falkon..."
execute sudo apt install -y falkon

echo "========================================="
if [[ "$DRY_RUN" -eq 1 ]]; then
    echo " Simulação do Falkon concluída!          "
else
    echo " Falkon instalado com sucesso!           "
fi
echo "========================================="