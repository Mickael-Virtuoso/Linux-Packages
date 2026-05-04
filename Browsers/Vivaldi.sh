#!/bin/bash

set -e
DRY_RUN=0

for arg in "$@"; do
    if [[ "$arg" == "--dry-run" ]]; then
        DRY_RUN=1
        echo -e "\n⚠️  [MODO DRY-RUN] Simulando instalação do Vivaldi...\n"
    fi
done

execute() {
    if [[ "$DRY_RUN" -eq 1 ]]; then
        echo "  [DRY-RUN] Executaria: $*"
    else
        "$@"
    fi
}

execute_pipe() {
    local input_text="$1"
    local output_file="$2"
    if [[ "$DRY_RUN" -eq 1 ]]; then
        echo "  [DRY-RUN] Escreveria: '$input_text' em '$output_file'"
    else
        echo "$input_text" | sudo tee "$output_file" > /dev/null
    fi
}

echo "========================================="
echo " Instalando Vivaldi Browser (Stable)     "
echo "========================================="

# 1. Chave GPG
echo "-> Importando chave GPG do Vivaldi..."
if [[ "$DRY_RUN" -eq 1 ]]; then
    echo "  [DRY-RUN] Baixaria a chave de https://repo.vivaldi.com/archive/linux_signing_key.pub"
else
    wget -qO- https://repo.vivaldi.com/archive/linux_signing_key.pub | gpg --dearmor | sudo tee /usr/share/keyrings/vivaldi-browser.gpg > /dev/null
fi

# 2. Repositório
echo "-> Adicionando repositório oficial..."
REPO_STRING="deb [signed-by=/usr/share/keyrings/vivaldi-browser.gpg arch=amd64] https://repo.vivaldi.com/archive/deb/ stable main"
REPO_FILE="/etc/apt/sources.list.d/vivaldi-browser.list"
execute_pipe "$REPO_STRING" "$REPO_FILE"

# 3. Instalação
echo "-> Atualizando e instalando vivaldi-stable..."
execute sudo apt update
execute sudo apt install -y vivaldi-stable

echo "========================================="
if [[ "$DRY_RUN" -eq 1 ]]; then
    echo " Simulação do Vivaldi concluída!         "
else
    echo " Vivaldi instalado com sucesso!          "
fi
echo "========================================="