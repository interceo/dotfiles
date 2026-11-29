{ writeShellApplication, coreutils, slurp, systemd, util-linux, wf-recorder }:
writeShellApplication {
  name = "screen-record-toggle";
  runtimeInputs = [ coreutils slurp systemd util-linux wf-recorder ];
  text = ''
    unit=hypr-screen-recording.service
    exec 9>"$XDG_RUNTIME_DIR/screen-record-toggle.lock"
    flock -n 9 || exit 0
    if systemctl --user is-active --quiet "$unit"; then
      systemctl --user stop "$unit"
      exit 0
    fi

    geometry=$(slurp -o) || exit 0
    mkdir -p "$HOME/Videos"
    file="$HOME/Videos/Recording-$(date +%Y%m%d-%H%M%S-%N).mp4"
    systemd-run --user --quiet --collect --unit="$unit" \
      --setenv=WAYLAND_DISPLAY="$WAYLAND_DISPLAY" --property=KillSignal=SIGINT \
      "${wf-recorder}/bin/wf-recorder" -g "$geometry" -f "$file"
  '';
}
