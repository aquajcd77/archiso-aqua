#!/usr/bin/env bash
# sincronizar.sh — ligação cumulativa limpa entre os repos Aqua.
#
# Copia para airootfs/ deste repo:
#   - branding de ../branding-aqua
#   - skel/configuração do GNOME de ../gnome-aqua
#
# Layouts reconhecidos (o primeiro que existir):
#   Branding:
#     ../branding-aqua/airootfs/  -> ./airootfs/ (overlay de raiz)
#     ../branding-aqua/{logo,wallpapers,login,calamares}/
#                                 -> ./airootfs/usr/share/aqua/branding/
#        TODO: destino final no sistema (ex.: /etc/calamares/branding,
#        fundos do GDM) por decidir; por agora fica em
#        /usr/share/aqua/branding sem fingir integração.
#   GNOME:
#     ../gnome-aqua/skel/ com etc/ ou usr/ dentro
#                                 -> ./airootfs/ (overlay de raiz;
#                                    é o layout actual do gnome-aqua)
#     ../gnome-aqua/skel/ simples -> ./airootfs/etc/skel/ e
#                                    ./airootfs/home/aqua/
#     ../gnome-aqua/airootfs/     -> ./airootfs/
#
# Propriedades:
#   - Idempotente: correr duas vezes dá o mesmo resultado.
#   - Cumulativo e limpo: só copia por cima, nunca apaga ficheiros.
#     Remover algo do branding/skel exige remoção manual aqui.
#   - Sem rsync: só cp -a, para correr em qualquer máquina de build.
#   - Repos irmãos em falta: avisa e continua (não falha), para o
#     perfil poder ser construído sozinho como prova base. O aviso
#     fica visível no log; branding/skel em falta NÃO é silencioso.
#   - O conteúdo copiado NÃO deve ser commitado neste repo: é gerado
#     a partir dos repos irmãos antes do build.
set -euo pipefail

cd "$(dirname "$0")"
raiz="$(pwd)"
branding="$raiz/../branding-aqua"
gnome="$raiz/../gnome-aqua"
destino="$raiz/airootfs"

mkdir -p "$destino"

copiar() {
    # copiar <origem-dir> <destino-dir>
    local origem="$1" alvo="$2"
    mkdir -p "$alvo"
    cp -a "$origem/." "$alvo/"
    echo "sincronizar: $origem -> $alvo"
}

# --- Branding ---
if [[ -d "$branding/airootfs" ]]; then
    copiar "$branding/airootfs" "$destino"
elif [[ -d "$branding/logo" || -d "$branding/wallpapers" \
     || -d "$branding/login" || -d "$branding/calamares" ]]; then
    for parte in logo wallpapers login calamares; do
        if [[ -d "$branding/$parte" ]]; then
            copiar "$branding/$parte" \
                "$destino/usr/share/aqua/branding/$parte"
        fi
    done
else
    echo "AVISO: branding não encontrado em $branding" >&2
    echo "       (esperado airootfs/ ou logo/wallpapers/login/calamares)" >&2
fi

# --- GNOME ---
if [[ -d "$gnome/skel/etc" || -d "$gnome/skel/usr" ]]; then
    copiar "$gnome/skel" "$destino"
elif [[ -d "$gnome/skel" ]]; then
    copiar "$gnome/skel" "$destino/etc/skel"
    copiar "$gnome/skel" "$destino/home/aqua"
elif [[ -d "$gnome/airootfs" ]]; then
    copiar "$gnome/airootfs" "$destino"
else
    echo "AVISO: skel do GNOME não encontrado em $gnome" >&2
    echo "       (esperado $gnome/skel ou $gnome/airootfs)" >&2
fi

# --- Modos e symlinks ---
# Upload web do GitHub não preserva executáveis nem symlinks; repô-los
# aqui garante o mesmo resultado venha o clone de push git ou de upload.
chmod +x "$raiz/profiledef.sh" "$raiz/sincronizar.sh" 2>/dev/null || true
for executavel in \
    "$destino/usr/local/bin/aqua-theme.sh" \
    "$destino/usr/local/bin/aqua-lixo-propriedades" \
    "$destino/usr/share/applications/aqua-tor-modo.desktop" \
    "$destino/etc/skel/Desktop/aqua-install.desktop"; do
    [[ -f "$executavel" ]] && chmod +x "$executavel"
done
mkdir -p "$destino/etc/systemd/system/multi-user.target.wants"
ln -sfn /usr/lib/systemd/system/graphical.target \
    "$destino/etc/systemd/system/default.target"
ln -sfn /usr/lib/systemd/system/gdm.service \
    "$destino/etc/systemd/system/display-manager.service"
ln -sfn /usr/lib/systemd/system/NetworkManager.service \
    "$destino/etc/systemd/system/multi-user.target.wants/NetworkManager.service"

echo "sincronizar: concluído."
