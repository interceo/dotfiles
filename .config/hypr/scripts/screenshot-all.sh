#!/bin/sh
# Снимок всех мониторов одним кадром -> буфер обмена (без файла на диске).
# hyprshot так не умеет, поэтому grim напрямую.

if ! command -v grim >/dev/null 2>&1 || ! command -v wl-copy >/dev/null 2>&1; then
    # grim и wl-copy не стоят в системе сами по себе — только как зависимости
    # hyprshot. Берём их пути из PATH его nix-обёртки.
    wrapper=$(readlink -f "$(command -v hyprshot)")
    extra=$(grep -ao "/nix/store/[^':]*/bin" "$wrapper" | tr '\n' ':')
    PATH="$extra$PATH"
fi

grim - | wl-copy --type image/png
