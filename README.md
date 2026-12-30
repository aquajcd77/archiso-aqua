# archiso-aqua

Perfil archiso de raiz do Aqua, GNOME primeiro como prova. Parte do plano
de organização em repos separados (org Aqua): este repo trata só da
imagem ISO; branding e configuração do GNOME vivem nos repos irmãos
`branding-aqua` e `gnome-aqua` e entram aqui pelo `sincronizar.sh`.

## Estado (honesto)

- Perfil preparado **localmente**. Nada foi publicado.
- **Build completo NÃO provado**: nenhum ISO foi construído a partir
  deste perfil, e arranque/instalação não foram testados.
- O workflow de CI (`.github/workflows/gnome.yml`) está escrito mas
  **não foi corrido**; só corre manualmente (`workflow_dispatch`).
- Sem instalador gráfico (ver Calamares abaixo): por agora é uma
  imagem live de prova.

## Estrutura

- `profiledef.sh` — definição do perfil (iso_name `aqua`, bootmodes
  BIOS syslinux + UEFI systemd-boot, permissões de ficheiros).
- `packages.x86_64` — base independente do desktop + secção GNOME
  substituível.
- `pacman.conf` — só core/extra/multilib, **sem Chaotic-AUR**.
- `airootfs/` — sistema live mínimo: pt-PT, teclado português,
  hostname `aqua`, os-release Aqua, sudo para o grupo `wheel`,
  utilizador `aqua`, NetworkManager e GDM activados.
- `syslinux/`, `efiboot/`, `grub/` — configurações de arranque.
- `sincronizar.sh` — copia branding e skel dos repos irmãos para
  `airootfs/` (idempotente, cumulativo, nunca apaga).
- `.github/workflows/gnome.yml` — build manual com mkarchiso em
  contentor Arch, artefacto, falha se o ISO passar de 2 GB.

## Como construir (quando for altura)

Numa máquina Arch (ou contentor Arch privilegiado):

```bash
sudo pacman -S archiso
./sincronizar.sh
sudo mkarchiso -v -w /tmp/archiso-work -o out .
```

Isto ainda não foi executado com sucesso a partir deste perfil.

## Prova feita

- `bash -n profiledef.sh` e `bash -n sincronizar.sh` limpos.
- YAML do workflow validado com o parser `yaml` do Python.
- `sincronizar.sh` testado numa cópia em `/tmp` com os layouts reais
  dos repos irmãos (`gnome-aqua/skel/` é overlay de raiz com `etc/` e
  `usr/`; `branding-aqua/` tem `logo/`, `wallpapers/`, `login/`,
  `calamares/`): copiou para os destinos certos e a segunda corrida
  deu o mesmo resultado (idempotente). O conteúdo copiado não é
  commitado neste repo.
- ShellCheck não estava disponível na máquina de preparação.

## Decisões registadas

- **Password do utilizador live**: conta `aqua` (e `root`) **bloqueada**
  (`!` no `etc/shadow`), sem hash de password conhecida neste repo.
  Consequência: sem autologin, o GDM não deixa entrar. O autologin
  está preparado mas comentado em `airootfs/etc/gdm/custom.conf`.
  Decisão pendente: autologin live, password live conhecida (com o
  risco registado), ou outra via.
- **Calamares**: não está nos repositórios oficiais do Arch, por isso
  não está em `packages.x86_64`. Incluí-lo exige AUR ou repositório
  próprio — pendente. Não fingir que está resolvido.
- **Língua**: mantém-se pt-PT (locale, teclado, menus). A proposta de
  inglês/teclado US por omissão está por decidir.
- **Chaotic-AUR**: fora do `pacman.conf` até decisão.
- **Licença**: por decidir; sem ficheiro LICENSE de propósito.
- **Nome da organização**: por escolher; `iso_publisher` é só "Aqua".

## Pendentes / TODO

- Confirmar nomes de bootmodes, placeholders de arranque, hooks do
  mkinitcpio e keymap contra as versões instaladas no primeiro build.
- Confirmar nomes de pacotes GNOME (ex.: `gnome-terminal` vs `ptyxis`).
- `etc/passwd`/`etc/group` mínimos: confirmar que os utilizadores de
  sistema (gdm, networkmanager, …) são criados por sysusers no build
  e no arranque; se não, listar os necessários como faz o releng.
- Geração do locale pt_PT no sistema live por provar.
- Layout real dos repos `branding-aqua`/`gnome-aqua` e como o CI os
  obtém (hoje o CI constrói sem branding/skel e avisa).
- GRUB: decidir se fica como bootmode ou sai (`grub/grub.cfg` é
  alternativa; o bootmode UEFI actual é systemd-boot).
- Tamanho final do ISO face ao limite de 2 GB: desconhecido até ao
  primeiro build.
