{ lib, buildGoModule, makeWrapper, mpv, ffmpeg-headless, source }:
buildGoModule {
  pname = "yamusic";
  version = "0.2.0";
  src = lib.cleanSourceWith {
    src = source;
    filter = path: type:
      let
        relative = lib.removePrefix (toString source + "/") path;
        top = builtins.head (lib.splitString "/" relative);
      in builtins.elem top [ "cmd" "internal" "go.mod" "go.sum" ];
  };
  vendorHash = "sha256-06IcUJShE/ra9DNXYEtFhqFZ7pi31eU5ZyNhOxIMTBc=";
  subPackages = [ "cmd/yamusic" ];
  nativeBuildInputs = [ makeWrapper ];
  checkPhase = ''
    runHook preCheck
    go test ./...
    runHook postCheck
  '';
  postInstall = ''
    wrapProgram "$out/bin/yamusic" --prefix PATH : ${lib.makeBinPath [ mpv ffmpeg-headless ]}
  '';
  meta = {
    description = "Yandex Music terminal client";
    mainProgram = "yamusic";
    platforms = lib.platforms.linux;
  };
}
