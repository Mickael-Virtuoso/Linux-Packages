#!/bin/bash

set -e
DRY_RUN=0

for arg in "$@"; do
    if [[ "$arg" == "--dry-run" ]]; then
        DRY_RUN=1
        echo -e "\n⚠️  [MODO DRY-RUN] Simulando instalação do Yandex...\n"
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
echo " Instalando Yandex Browser (Beta/Stable) "
echo "========================================="

echo "-> Importando chave GPG..."
if [[ "$DRY_RUN" -eq 1 ]]; then
    echo "  [DRY-RUN] wget https://repo.yandex.ru/yandex-browser/YANDEX-BROWSER-KEY.GPG"
else
    wget -qO- https://repo.yandex.ru/yandex-browser/YANDEX-BROWSER-KEY.GPG | gpg --dearmor | sudo tee /usr/share/keyrings/yandex.gpg > /dev/null
fi

echo "-> Adicionando repositório..."
if [[ "$DRY_RUN" -eq 1 ]]; then
    echo "  [DRY-RUN] Adicionaria deb para repo.yandex.ru"
else
    echo "deb [signed-by=/usr/share/keyrings/yandex.gpg] http://repo.yandex.ru/yandex-browser/deb beta main" | sudo tee /etc/apt/sources.list.d/yandex-browser.list > /dev/null
fi

echo "-> Instalando yandex-browser-beta..."
execute sudo apt update
execute sudo apt install -y yandex-browser-beta

echo "========================================="
echo " Yandex instalado com sucesso!           "
echo "========================================="