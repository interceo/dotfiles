# NixOS на `nixos`

Снимок рабочего `~/nixos` со штатным `flake.lock`. Настройки машины лежат в
`hosts/nixos/`, общие модули, патчи и дотфайлы — в `portable/`.
`Super+Enter` открывает Shitty (`st`). Herdr при старте Hyprland запускается
в Kitty. Правило просмотрщика Telegram находится в `hosts/nixos/hyprland.lua`.

## Сборка

Флейку нужны локальные Git checkout по путям из `flake.nix`.

| Каталог | Закреплённый коммит |
| --- | --- |
| `~/project/shitty` | `c89847ec9d648ae59636f043163fcba66ec73247` |
| `~/project/yamusic` | `97cf9e794e13346153e08c72e604ab0493f6f3b6` |

Поверх закреплённого Shitty флейк применяет патчи прозрачности и Kitty
Graphics из `portable/packages/shitty/`. Статичный логотип в Herdr
проверяется командой `fastfetch --logo-type kitty`.

Из корня репозитория:

```sh
nix build "path:$PWD/nix#nixosConfigurations.nixos.config.system.build.toplevel" \
  --no-update-lock-file --out-link /tmp/nixos-candidate
```

Алиасы `update` и `upgrade` используют `~/nixos`. Для установки из другой
директории укажите путь явно в `nixos-rebuild`. При переносе на другое
железо сначала подставьте локальные диски, GPU, мониторы и пользователя.
Реквизиты для `/mnt/raid1` хранятся в
`/var/lib/nixos-secrets/smb-credentials` с владельцем `root:root` и правами
`0600`. Для темы экрана блокировки хост использует
`~/project/hyprlock-layout15/hyprlock.conf`.
