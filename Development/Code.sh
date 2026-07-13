#!/bin/bash
set -e

BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source ".shared/dryRun.sh"
source ".shared/connect.sh"
source ".shared/install.sh"

check_dry_run "$@"

APP_NAME="Visual Studio Code"
VERSIONS=("Stable" "Insiders" "Exploration" "Cancelar")

echo "========================================="
echo "   Gerenciador Inteligente: $APP_NAME"
echo "========================================="

SELECTED_VERSION=$(get_user_selection "$APP_NAME" "${VERSIONS[@]}")

if [ "$SELECTED_VERSION" == "CANCELLED" ] || [ "$SELECTED_VERSION" == "Cancelar" ] || [ -z "$SELECTED_VERSION" ]; then
    echo -e "\n❌ Operação abortada."
    exit 0
fi

case "$SELECTED_VERSION" in
    "Stable")      PKG_NAME="code" ;;
    "Insiders")    PKG_NAME="code-insiders" ;;
    "Exploration") PKG_NAME="code-exploration" ;;
esac

# Dados Técnicos (Agora passados separadamente para o motor decidir o formato)
GPG_NAME="microsoft.gpg"
GPG_URL="https://packages.microsoft.com/keys/microsoft.asc"
REPO_ID="vscode"
REPO_URL="https://packages.microsoft.com/repos/code"
SUITE="stable"
COMPONENTS="main"

# Execução (O install.sh precisará ser levemente ajustado para aceitar esses novos parâmetros)
central_install "apt" "$PKG_NAME" "$GPG_NAME" "$GPG_URL" "$REPO_ID" "$REPO_URL" "$SUITE" "$COMPONENTS"

echo "========================================="
echo " ✅ $PKG_NAME instalado com sucesso! "
echo "========================================="