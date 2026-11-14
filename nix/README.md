# NixOS

Снимок `/etc/nixos`: `flake.nix`, исходный `flake.lock`, системный конфиг,
Home Manager и аппаратная конфигурация. Lock-файл сохраняет текущие ревизии
Nixpkgs, Home Manager и отдельных пакетов; для воспроизведения не обновлять его.

Проверка и применение из корня репозитория:

```sh
nix flake check ./nix --no-update-lock-file
sudo nixos-rebuild switch --flake ./nix#nixos
```

Перед использованием Git-флейка новые файлы должны быть добавлены в Git.
На другом компьютере нужно заменить `hardware-configuration.nix`, UUID дисков,
параметры GPU/VFIO, сетевые ресурсы и пользователя `interceo`.
Настройки мониторов находятся в `../.config/hypr/hyprland.lua`.

Пароль SMB из исходной конфигурации исключён. Для монтирования `/mnt/raid1`
отдельно создать `/etc/smb-credentials`, владелец `root:root`, права `0600`:

```ini
username=YOUR_USER
password=YOUR_PASSWORD
domain=WORKGROUP
```

Home Manager сохраняет алиасы `update` и `upgrade` с путём `/etc/nixos`.
Чтобы использовать их, скопировать туда содержимое `nix/`; иначе запускать
`nixos-rebuild` с явным путём к флейку, как выше.

Патчи взяты из действующего `/etc/nixos` и применяются в этом порядке
через `programs.hyprland.package` в `configuration.nix`:

1. `hyprland-noscreenshare.patch` — исключение приватных окон и связанных
   поверхностей из захвата экрана, сохранение публичных метаданных фокуса.
2. `hyprland-scratch.patch` — нативный скретчпад в стиле i3, именованные мешки,
   Lua-диспетчеры `hl.dsp.scratch` и правило окна `scratch`.

База патчей: Hyprland 0.57.0 из Nixpkgs
`1c89083e451e891152365b799595cf7790a43325` (закреплён в `flake.lock`).
При обновлении Nixpkgs патчи могут потребовать переноса на новую версию.
