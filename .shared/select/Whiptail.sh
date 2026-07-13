#!/bin/bash

# --- Validação e Auto-Instalação (Tese: No Check User Terminal) ---
if ! command -v whiptail >/dev/null 2>&1; then
    # O usuário não precisa sair do script; o script resolve a pendência
    if [ "$DRY_RUN" -eq 1 ]; then
        echo -e "\n[DRY-RUN] O pacote 'whiptail' seria instalado agora."
    else
        echo -e "\n[!] Preparando interface visual (instalando whiptail)..."
        sudo apt-get update -qq && sudo apt-get install -y whiptail -qq > /dev/null 2>&1
    fi
fi

# --- Função agnóstica para Whiptail ---
show_whiptail_menu() {
    local TITLE="$1"
    local TEXT="$2"
    shift 2
    local OPTIONS=("$@")
    local MENU_ARGS=()
    
    for i in "${!OPTIONS[@]}"; do
        MENU_ARGS+=("$((i+1))" "${OPTIONS[$i]}")
    done

    # Execução do Whiptail
    CHOICE=$(whiptail --title "$TITLE" --menu "$TEXT" 15 60 "${#OPTIONS[@]}" "${MENU_ARGS[@]}" 3>&1 1>&2 2>&3)
    
    if [ -z "$CHOICE" ]; then
        return 1 # Usuário cancelou ou fechou a janela
    else
        # Retorna o valor do array baseado no índice escolhido
        echo "${OPTIONS[$((CHOICE-1))]}"
    fi
}