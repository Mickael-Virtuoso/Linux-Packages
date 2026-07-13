#!/bin/bash

show_purebash_menu() {
    local OPTIONS=("$@")
    local selected=0
    
    # Comente esta linha para testar se o TTY é o problema
    # if [[ ! -t 0 ]]; then return 1; fi

    # Força a interface a aparecer no stderr para não sujar a variável RESULT
    exec 3>&1 # Salva o stdout original
    echo -e "\e[?25l" >&2 # Esconde o cursor (no stderr)

    while true; do
        # Renderiza a interface no stderr
        echo -e "\033[H\033[J" >&2 # Limpa a tela de forma mais leve que 'clear'
        echo "=== Selecione a versão (Setas e Enter) ===" >&2
        for i in "${!OPTIONS[@]}"; do
            if [ $i -eq $selected ]; then
                echo -e "\e[1;32m > ${OPTIONS[$i]} \e[0m" >&2
            else
                echo "   ${OPTIONS[$i]}" >&2
            fi
        done

        # LÊ O TECLADO DIRETAMENTE DO TTY
        if ! read -rsn3 -t 30 key < /dev/tty; then 
            echo -e "\e[?25h" >&2
            return 1
        fi

        case "$key" in
            $'\e[A') ((selected--)); [ $selected -lt 0 ] && selected=$((${#OPTIONS[@]} - 1)) ;;
            $'\e[B') ((selected++)); [ $selected -ge ${#OPTIONS[@]} ] && selected=0 ;;
            "") break ;;
        esac
    done

    echo -e "\e[?25h" >&2 # Mostra o cursor
    
    # Retorna o resultado final para o stdout original (que vai para a variável)
    echo "${OPTIONS[$selected]}" >&3
    exec 3>&- # Fecha o descritor
    return 0
}