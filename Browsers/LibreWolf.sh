#!/bin/bash
set -e
DRY_RUN=0

for arg in "$@"; do
    [[ "$arg" == "--dry-run" ]] && DRY_RUN=1
done

execute() {
    if [[ "$DRY_RUN" -eq 1 ]]; then
        echo "  [DRY-RUN] Executaria: $*"
    else
        "$@"
    fi
}

echo "========================================="
echo " Instalando LibreWolf via Extrepo        "
echo "========================================="

# 1. Instalar o extrepo
echo "-> Instalando ferramenta extrepo..."
execute sudo apt update
execute sudo apt install -y extrepo

# 2. Habilitar o repositório do LibreWolf
echo "-> Habilitando repositório librewolf via extrepo..."
execute sudo extrepo enable librewolf

# 3. Sincronizar e Instalar
echo "-> Atualizando índices e instalando librewolf..."
execute sudo apt update
execute sudo apt install -y librewolf

echo "========================================="
if [[ "$DRY_RUN" -eq 1 ]]; then
    echo " Simulação concluída!                    "
else
    echo " LibreWolf instalado com sucesso!        "
fi
echo "========================================="