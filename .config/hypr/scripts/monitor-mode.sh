#!/bin/sh
# Переключение режима мониторов: both | left | right | toggle-left | toggle-right
# left/right — какой монитор ОСТАЁТСЯ включённым; второй отключается, все
# воркспейсы и их правила переезжают на оставшийся. Режим переживает перезапуск.
state="$HOME/.cache/hypr-monitor-mode"
cur=$(cat "$state" 2>/dev/null || echo both)

case "$1" in
    both|left|right) new=$1 ;;
    toggle-left)     [ "$cur" = left ]  && new=both || new=left ;;
    toggle-right)    [ "$cur" = right ] && new=both || new=right ;;
    *) echo "usage: $0 both|left|right|toggle-left|toggle-right (сейчас: $cur)"; exit 1 ;;
esac

if [ "$new" = both ]; then rm -f "$state"; else echo "$new" > "$state"; fi
hyprctl reload >/dev/null
echo "monitor mode: $new"
