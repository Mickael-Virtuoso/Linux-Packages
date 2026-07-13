#!/bin/bash

# .shared/install.sh
# Maestro de portabilidade do ecossistema NULLARIS

BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$BASE_DIR/install/apt.sh"

central_install() {
    local METHOD="$1"
    
    # 1. Valida SUDO logo no início para evitar paradas no meio do processo
    check_sudo_privileges

    case "$METHOD" in
        "apt")
            # Argumentos esperados para o motor APT inteligente:
            # $2: PKG_NAME, $3: GPG_NAME, $4: GPG_URL, $5: REPO_ID, $6: REPO_URL, $7: SUITE, $8: COMPONENTS
            local APP_PKG="$2"
            local GPG_NAME="$3"
            local GPG_URL="$4"
            local REPO_ID="$5"
            local REPO_URL="$6"
            local SUITE="$7"
            local COMPONENTS="$8"

            # Repassa os dados para o motor especializado
            add_gpg_key "$GPG_NAME" "$GPG_URL"
            add_repository "$REPO_ID" "$REPO_URL" "$SUITE" "$COMPONENTS" "$GPG_NAME"
            install_package "$APP_PKG"
            ;;

        "flatpak")
            echo "-> [MÓDULO] Suporte a Flatpak planejado para futuras versões do NULLARIS."
            ;;

        "binary")
            echo "-> [MÓDULO] Suporte a Binários genéricos planejado."
            ;;

        *)
            echo "❌ [ERRO] Método '$METHOD' não suportado pelo orquestrador."
            return 1
            ;;
    esac
}