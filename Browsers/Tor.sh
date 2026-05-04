#!/bin/bash

set -e
DRY_RUN=0

for arg in "$@"; do
    if [[ "$arg" == "--dry-run" ]]; then
        DRY_RUN=1
        echo -e "\n⚠️  [MODO DRY-RUN] Simulando instalação do Tor Browser...\n"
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
echo " Instalando Tor Browser Launcher         "
echo "========================================="

echo "-> Atualizando índices..."
execute sudo apt update

echo "-> Instalando torbrowser-launcher..."
execute sudo apt install -y torbrowser-launcher

echo "-> Iniciando download dos binários do Tor Project..."
# O launcher tentará abrir a interface para baixar e verificar o GPG
execute torbrowser-launcher

echo "========================================="
if [[ "$DRY_RUN" -eq 1 ]]; then
    echo " Simulação do Tor concluída!             "
else
    echo " Tor Browser Launcher instalado!         "
    echo " (Tor Browser selecionado e instalado) "
fi
echo "========================================="