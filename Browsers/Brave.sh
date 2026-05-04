#!/bin/bash

# Interrompe o script imediatamente se algum comando falhar (útil para execuções reais)
set -e

# Variável de controle
DRY_RUN=0

# Parseia os argumentos passados na linha de comando
for arg in "$@"; do
    if [[ "$arg" == "--dry-run" ]]; then
        DRY_RUN=1
        echo -e "\n⚠️  [MODO DRY-RUN ATIVADO] Nenhuma alteração real será feita no sistema.\n"
    fi
done

# ==========================================
# Funções Auxiliares de Execução
# ==========================================

# Wrapper para comandos simples (apt, curl, etc)
execute() {
    if [[ "$DRY_RUN" -eq 1 ]]; then
        echo "  [DRY-RUN] Executaria: $*"
    else
        "$@"
    fi
}

# Wrapper específico para comandos que usam pipe ( | ) e redirecionamento de texto
execute_pipe() {
    local input_text="$1"
    local output_file="$2"
    
    if [[ "$DRY_RUN" -eq 1 ]]; then
        echo "  [DRY-RUN] Escreveria o seguinte texto:"
        echo "            '$input_text'"
        echo "  [DRY-RUN] No arquivo destino:"
        echo "            '$output_file'"
    else
        echo "$input_text" | sudo tee "$output_file" > /dev/null
    fi
}

# ==========================================
# Início da Lógica de Instalação
# ==========================================

echo "========================================="
echo " Iniciando a instalação do Brave Browser "
echo "========================================="

# Verifica dependências
if ! command -v curl &> /dev/null; then
    echo "-> 'curl' não encontrado. Instalando..."
    execute sudo apt update
    execute sudo apt install -y curl
fi

echo "-> Baixando a chave GPG oficial do Brave..."
execute sudo curl -fsSLo /usr/share/keyrings/brave-browser-archive-keyring.gpg https://brave-browser-apt-release.s3.brave.com/brave-browser-archive-keyring.gpg

echo "-> Adicionando o repositório oficial do Brave às sources do sistema..."
REPO_STRING="deb [signed-by=/usr/share/keyrings/brave-browser-archive-keyring.gpg] https://brave-browser-apt-release.s3.brave.com/ stable main"
REPO_FILE="/etc/apt/sources.list.d/brave-browser-release.list"
execute_pipe "$REPO_STRING" "$REPO_FILE"

echo "-> Atualizando a lista de pacotes..."
execute sudo apt update

echo "-> Instalando o pacote brave-browser..."
execute sudo apt install -y brave-browser

echo "========================================="
if [[ "$DRY_RUN" -eq 1 ]]; then
    echo " Simulação (--dry-run) concluída!        "
else
    echo " Brave Browser instalado com sucesso!    "
fi
echo "========================================="