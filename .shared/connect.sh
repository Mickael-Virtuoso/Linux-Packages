#!/bin/bash

# Detecta o diretório onde este script (connect.sh) reside
BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Importa o Whiptail usando o caminho absoluto detectado
source "$BASE_DIR/select/Whiptail.sh"
source "$BASE_DIR/select/PureBash.sh"

# A função agora gerencia a resiliência
# $1 = Nome do Aplicativo
# $2... = Versões disponíveis
get_user_selection() {
    local APP_NAME="$1"
    shift
    local VERSIONS=("$@")
    local RESULT

    # 1. Tenta PureBash primeiro (Aqui estava o erro, chamando whiptail antes)
    # Usamos "|| true" para que o 'set -e' do Code.sh não mate o script se falhar
    RESULT=$(show_purebash_menu "${VERSIONS[@]}") || true
    
    # 2. Se o PureBash falhar (RESULT vazio), tenta o Whiptail
    if [ -z "$RESULT" ]; then
        if command -v whiptail >/dev/null 2>&1; then
            # Definimos um texto padrão caso a variável $TEXT não exista
            local MSG="Seletor alternativo para $APP_NAME:"
            RESULT=$(show_whiptail_menu "$APP_NAME" "$MSG" "${VERSIONS[@]}") || RESULT="CANCELLED"
        else
            # 3. Fallback final: Entrada de texto simples (Tese: No Check User Terminal)
            echo -e "\n[!] Interfaces visuais indisponíveis."
            echo -e "Opções: ${VERSIONS[*]}"
            read -p "Digite a versão desejada: " RESULT
        fi
    fi

    # Garante que não retorne vazio para o Code.sh
    echo "${RESULT:-CANCELLED}"
}