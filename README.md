# Dotfiles для NixOS и Hyprland

В `.config/` лежат настройки рабочего стола, в `nix/` — флейк машины
`nixos`. В дотфайлы входят Herdr с темой Catppuccin и общими хоткеями,
Shitty, Fastfetch, Hyprland, Waybar, Rofi и тема SwayNotificationCenter.

Обновить снимок из `~/.config` и `~/nixos` можно командой `./update.sh`.
Пути задаются через `XDG_CONFIG_HOME` и `NIXOS_CONFIG_DIR`. Скрипт
копирует указанные в нём файлы. Настройки локального плагина Herdr,
снимки сессий, журналы и секреты хранятся вне репозитория.

Для установки скопируйте нужные дотфайлы в `~/.config`, предварительно
сохранив свои. Home Manager устанавливает свои фрагменты из флейка.
Актуальная настройка Zsh находится в `nix/hosts/nixos/home.nix` и
`nix/portable/dotfiles/zsh/personal.zsh`.

[Сборка и локальные зависимости NixOS](nix/README.md)
