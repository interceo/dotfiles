{ pkgs, ... }:
let
  withNice = nice: names: map (name: { inherit name nice; }) names;
in {
  services.ananicy = {
    enable = true;
    package = pkgs.ananicy-cpp;
    # Keep this policy local instead of importing a system-wide community ruleset.
    rulesProvider = pkgs.writeTextDir "00-local.rules" "";
    settings = {
      apply_nice = true;
      apply_latnice = false;
      apply_sched = false;
      apply_ioclass = false;
      apply_ionice = false;
      apply_oom_score_adj = false;
      apply_cgroup = false;
      apply_cpuset = false;
      cgroup_load = false;
      type_load = false;
      # Also pick up processes that change their names after exec.
      check_freq = 15;
    };
    # Nixpkgs' ananicy-cpp strips the .<name>-wrapped executable suffix.
    extraRules = withNice (-10) [ "Hyprland" ]
      ++ withNice (-5) [ "kitty" "Telegram" "firefox" ]
      ++ [
        {
          # Firefox rewrites argv[0] in content/media subprocesses. Ananicy
          # sees the basename of its appDir followed by the process ID/type.
          name = "firefox-content";
          name_regex = "^browser [0-9]+ (tab|rdd|utility|socket)$";
          nice = -5;
        }
      ]
      # Shells must not pass kitty's elevated priority on to build commands.
      ++ withNice 0 [ "zsh" "bash" "sh" "fish" ]
      ++ withNice 10 [
        "nix-daemon"
        "make" "gmake" "ninja" "cmake" "meson"
        "gcc" "g++" "cc" "c++" "cc1" "cc1plus"
        "clang" "clang++" "ld" "ld.bfd" "ld.gold" "ld.lld" "lld"
        "rustc" "cargo"
      ];
  };
}
