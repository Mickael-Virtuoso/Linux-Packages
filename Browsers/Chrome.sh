#!/bin/bash

# Interrompe o script em caso de erro
set -e

# Variável de controle
DRY_RUN=0

# Parseia os argumentos
for arg in "$@"; do
    if [[ "$arg" == "--dry-run" ]]; then
        DRY_RUN=1
        echo -e "\n⚠️  [MODO DRY-RUN ATIVADO] Simulando instalação do Chrome...\n"
    fi
done

# ==========================================
# Funções Auxiliares (Padrão)
# ==========================================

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
        echo "  [DRY-RUN] Escreveria: '$input_text'"
        echo "  [DRY-RUN] Em: '$output_file'"
    else
        echo "$input_text" | sudo tee "$output_file" > /dev/null
    fi
}

# ==========================================
# Lógica de Instalação do Chrome
# ==========================================

echo "========================================="
echo " Instalando Google Chrome (Stable)       "
echo "========================================="

# 1. Dependências
if ! command -v curl &> /dev/null; then
    echo "-> Instalando curl..."
    execute sudo apt update
    execute sudo apt install -y curl
fi

# 2. Chave GPG
echo "-> Importando chave GPG do Google..."
# O Google usa um formato que o apt moderno prefere via gpg --dearmor
if [[ "$DRY_RUN" -eq 1 ]]; then
    echo "  [DRY-RUN] Baixaria e converteria a chave para /usr/share/keyrings/google-chrome.gpg"
else
    curl -fsSL https://dl.google.com/linux/linux_signing_key.pub | gpg --dearmor | sudo tee /usr/share/keyrings/google-chrome.gpg > /dev/null
fi

# 3. Repositório
echo "-> Adicionando repositório oficial..."
REPO_STRING="deb [arch=amd64 signed-by=/usr/share/keyrings/google-chrome.gpg] http://dl.google.com/linux/chrome/deb/ stable main"
REPO_FILE="/etc/apt/sources.list.d/google-chrome.list"
execute_pipe "$REPO_STRING" "$REPO_FILE"

# 4. Instalação
echo "-> Atualizando e instalando..."
execute sudo apt update
execute sudo apt install -y google-chrome-stable

echo "========================================="
if [[ "$DRY_RUN" -eq 1 ]]; then
    echo " Simulação do Chrome finalizada!         "
else
    echo " Google Chrome instalado com sucesso!    "
fi
echo "========================================="