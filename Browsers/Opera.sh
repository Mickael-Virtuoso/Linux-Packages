#!/bin/bash

set -e
DRY_RUN=0

for arg in "$@"; do
    if [[ "$arg" == "--dry-run" ]]; then
        DRY_RUN=1
        echo -e "\n⚠️  [MODO DRY-RUN] Simulando instalação do Opera...\n"
    fi
done

execute() {
    if [[ "$DRY_RUN" -eq 1 ]]; then
        echo "  [DRY-RUN] Executaria: $*"
    else
        "$@"
    fi
}

echo "========================================="
echo " Instalando Opera Browser (Stable)       "
echo "========================================="

# O Opera depende do gnupg e curl para as chaves
execute sudo apt update
execute sudo apt install -y gpg curl

echo "-> Adicionando chave e repositório..."
if [[ "$DRY_RUN" -eq 1 ]]; then
    echo "  [DRY-RUN] Baixaria chave de https://deb.opera.com/archive.key"
else
    curl -fsSL https://deb.opera.com/archive.key | gpg --dearmor | sudo tee /usr/share/keyrings/opera-browser.gpg > /dev/null
    echo "deb [signed-by=/usr/share/keyrings/opera-browser.gpg] https://deb.opera.com/opera-stable/ stable non-free" | sudo tee /etc/apt/sources.list.d/opera-stable.list > /dev/null
fi

echo "-> Instalando opera-stable..."
execute sudo apt update
# O Opera as vezes pergunta sobre atualização do repositório no meio da instalação.
# O export abaixo tenta evitar prompts interativos.
export DEBIAN_FRONTEND=noninteractive
execute sudo apt install -y opera-stable

echo "========================================="
echo " Opera instalado com sucesso!            "
echo "========================================="