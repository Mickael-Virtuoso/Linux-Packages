#!/bin/bash

# Variável global de controle
DRY_RUN=0

# Função para inicializar e verificar os argumentos
check_dry_run() {
    for arg in "$@"; do
        if [[ "$arg" == "--dry-run" ]]; then
            DRY_RUN=1
            echo -e "\n⚠️  \e[1;33m[MODO DRY-RUN ATIVADO]\e[0m Simulando execução...\n"
        fi
    done
}

# Função para executar comandos ou apenas printar
execute() {
    if [[ "$DRY_RUN" -eq 1 ]]; then
        echo -e "  \e[1;34m[SIMULAÇÃO]\e[0m Executaria: $*"
    else
        "$@"
    fi
}

# Função para simular escrita de arquivos (Tee)
execute_pipe() {
    local input_text="$1"
    local output_file="$2"
    
    if [[ "$DRY_RUN" -eq 1 ]]; then
        echo -e "  \e[1;34m[SIMULAÇÃO]\e[0m Escreveria: '$input_text'"
        echo -e "  \e[1;34m[SIMULAÇÃO]\e[0m No arquivo: '$output_file'"
    else
        echo "$input_text" | sudo tee "$output_file" > /dev/null
    fi
}

# Exporta as funções para serem usadas por outros scripts
export -f execute
export -f execute_pipe