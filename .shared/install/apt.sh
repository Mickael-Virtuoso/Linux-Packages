#!/bin/bash

# .shared/apt.sh - Orquestrador Inteligente de Repositórios (DEB822 Support)

check_sudo_privileges() {
    if [[ "$DRY_RUN" -eq 1 ]]; then
        echo "-> [SYSTEM] Modo Dry-Run: Pulando validação de privilégios."
        return 0
    fi
    if [[ $EUID -ne 0 ]]; then
        echo "-> [SYSTEM] Validando acesso administrativo..."
        if ! sudo -v &>/dev/null; then
            echo "❌ [ERRO] Este script precisa de privilégios sudo."
            exit 1
        fi
    fi
}

add_gpg_key() {
    local KEY_NAME=$1
    local KEY_URL=$2
    local KEYRING_PATH="/usr/share/keyrings/$KEY_NAME"

    if [ -f "$KEYRING_PATH" ]; then
        echo "-> [APT] Chave $KEY_NAME já validada."
        return 0
    fi

    echo "-> [APT] Importando chave de segurança: $KEY_NAME..."
    if [[ "$DRY_RUN" -ne 1 ]]; then
        sudo apt update -qq && sudo apt install -y wget gpg &>/dev/null
        wget -qO- "$KEY_URL" | gpg --dearmor | sudo tee "$KEYRING_PATH" > /dev/null
    fi
}

add_repository() {
    local REPO_BASENAME=$1 # Ex: "vscode"
    local REPO_URL=$2      # Ex: "https://packages.microsoft.com/repos/code"
    local SUITE=$3         # Ex: "stable"
    local COMPONENTS=$4    # Ex: "main"
    local KEY_NAME=$5
    
    local KEY_PATH="/usr/share/keyrings/$KEY_NAME"
    local SOURCES_DIR="/etc/apt/sources.list.d"

    # --- INTELIGÊNCIA DE FORMATO ---
    # Verifica se a distro suporta o formato .sources (DEB822) 
    # Padronizado em distros mais novas como Debian 12+ e Ubuntu 24.04+
    local USE_DEB822=false
    if [ -d "$SOURCES_DIR" ] && apt-cache show apt | grep -q "Version: [3-9]"; then
        USE_DEB822=true
    fi

    # Define caminhos e remove duplicidade/legado
    sudo rm -f "$SOURCES_DIR/$REPO_BASENAME.list" "$SOURCES_DIR/$REPO_BASENAME.sources"

    if [ "$USE_DEB822" = true ]; then
        echo "-> [APT] Detectado suporte a DEB822. Configurando $REPO_BASENAME.sources..."
        local CONTENT="Types: deb\nURIs: $REPO_URL\nSuites: $SUITE\nComponents: $COMPONENTS\nSigned-By: $KEY_PATH"
        if [[ "$DRY_RUN" -eq 1 ]]; then
            echo -e "  [DRY-RUN] Criaria formato DEB822:\n$CONTENT"
        else
            echo -e "$CONTENT" | sudo tee "$SOURCES_DIR/$REPO_BASENAME.sources" > /dev/null
        fi
    else
        echo "-> [APT] Usando formato legado .list para $REPO_BASENAME..."
        local CONTENT="deb [arch=amd64,arm64,armhf signed-by=$KEY_PATH] $REPO_URL $SUITE $COMPONENTS"
        if [[ "$DRY_RUN" -eq 1 ]]; then
            echo "  [DRY-RUN] Criaria formato .list: $CONTENT"
        else
            echo "$CONTENT" | sudo tee "$SOURCES_DIR/$REPO_BASENAME.list" > /dev/null
        fi
    fi
}

install_package() {
    local PACKAGE=$1
    echo "-> [APT] Instalando: $PACKAGE"
    if [[ "$DRY_RUN" -ne 1 ]]; then
        sudo apt update -y
        sudo apt install -y "$PACKAGE"
    fi
}