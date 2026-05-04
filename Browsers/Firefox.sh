#!/bin/bash

# Interrompe o script em caso de erro
set -e

# Variável de controle
DRY_RUN=0

# Parseia os argumentos
for arg in "$@"; do
    if [[ "$arg" == "--dry-run" ]]; then
        DRY_RUN=1
        echo -e "\n⚠️  [MODO DRY-RUN] Simulando instalação do Firefox Stable via Mozilla Repo...\n"
    fi
done

# ==========================================
# Funções Auxiliares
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
# Lógica de Instalação do Firefox
# ==========================================

echo "========================================="
echo " Instalando Firefox (Mozilla Official)   "
echo "========================================="

# 1. Criar diretório para chaves se não existir
echo "-> Preparando diretório de chaves..."
execute sudo install -d -m 0755 /etc/apt/keyrings

# 2. Importar a chave de assinatura do repositório da Mozilla
echo "-> Importando chave GPG da Mozilla..."
if [[ "$DRY_RUN" -eq 1 ]]; then
    echo "  [DRY-RUN] Baixaria a chave de https://packages.mozilla.org/apt/repo-signing-key.gpg"
else
    wget -q https://packages.mozilla.org/apt/repo-signing-key.gpg -O- | sudo tee /etc/apt/keyrings/packages.mozilla.org.asc > /dev/null
fi

# 3. Adicionar o repositório à lista de fontes
echo "-> Adicionando repositório oficial da Mozilla..."
REPO_STRING="deb [signed-by=/etc/apt/keyrings/packages.mozilla.org.asc] https://packages.mozilla.org/apt mozilla main"
REPO_FILE="/etc/apt/sources.list.d/mozilla.list"
execute_pipe "$REPO_STRING" "$REPO_FILE"

# 4. Configurar prioridade do pacote (importante no Debian para preferir o Stable ao ESR)
echo "-> Configurando prioridade de pacotes (Pinning)..."
PIN_FILE="/etc/apt/preferences.d/mozilla"
PIN_CONTENT="Package: *
Pin: origin packages.mozilla.org
Pin-Priority: 1000"

if [[ "$DRY_RUN" -eq 1 ]]; then
    echo "  [DRY-RUN] Criaria arquivo de pinning em $PIN_FILE para priorizar o repo da Mozilla."
else
    echo "$PIN_CONTENT" | sudo tee "$PIN_FILE" > /dev/null
fi

# 5. Instalação
echo "-> Atualizando e instalando Firefox..."
execute sudo apt update
execute sudo apt install -y firefox

echo "========================================="
if [[ "$DRY_RUN" -eq 1 ]]; then
    echo " Simulação do Firefox concluída!         "
else
    echo " Firefox instalado com sucesso!          "
fi
echo "========================================="