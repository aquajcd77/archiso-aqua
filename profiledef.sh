#!/usr/bin/env bash
# shellcheck disable=SC2034
# Perfil archiso do Aqua — GNOME primeiro, como prova.
# Layout segue o perfil oficial releng do archiso.
# TODO: confirmar os nomes dos bootmodes contra a versão do archiso
# instalada na máquina de build (mudaram entre versões do archiso).
# Nomes actuais esperados: bios.syslinux e uefi.systemd-boot.

iso_name="aqua"
iso_label="AQUA_$(date +%Y%m)"
# TODO: publisher definitivo depende do nome da organização (por escolher).
iso_publisher="Aqua"
iso_application="Aqua Linux Live"
iso_version="$(date +%Y.%m.%d)"
install_dir="aqua"
buildmodes=('iso')
bootmodes=('bios.syslinux' 'uefi.systemd-boot')
arch="x86_64"
pacman_conf="pacman.conf"
airootfs_image_type="squashfs"
airootfs_image_tool_options=('-comp' 'xz' '-Xbcj' 'x86' '-b' '1M' '-Xdict-size' '1M')
file_permissions=(
  ["/etc/shadow"]="0:0:400"
  ["/etc/gshadow"]="0:0:400"
  ["/etc/sudoers.d/10-wheel"]="0:0:440"
  ["/home/aqua"]="1000:1000:750"
)
