# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{ config, lib, pkgs, nixpkgs-davinci, ... }:

{
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
    ];

  nix.package = pkgs.nixVersions.latest;

  # Use the systemd-boot EFI boot loader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.supportedFilesystems = [ "ntfs" ];
  
  # Use latest kernel.
  boot.kernelPackages = pkgs.linuxPackages_zen;
  boot.kernelParams = [
    "iommu=pt"
    "pcie_acs_override=downstream,multifunction"
    "vfio-pci.ids=1002:164e,1002:1640"
  ];
  boot.initrd.kernelModules = [ "vfio_pci" "vfio" "vfio_iommu_type1" ];
  boot.blacklistedKernelModules = [ "amdgpu" ];

  virtualisation.libvirtd.enable = true;
  programs.virt-manager.enable = true;

  networking = {
    hostName = "nixos";
    networkmanager.enable = true;
    firewall = {
        trustedInterfaces = [ "throne-tun" ];
        checkReversePath = false;
    };
  };

  # Set your time zone.
  time.timeZone = "Europe/Moscow";

  security.polkit.enable = true;
  nixpkgs.config.allowUnfree = true;
  hardware.graphics.enable = true;
  services.xserver.videoDrivers = [ "nvidia" ];

  hardware.nvidia = {
    modesetting.enable = true;
    open = true;
    nvidiaSettings = true;
    package = config.boot.kernelPackages.nvidiaPackages.latest;
    powerManagement.enable = false;
  };

  nix.settings = {
    substituters = [ "https://cache.nixos-cuda.org" ];
    trusted-public-keys = [ "cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M=" ];
  };

  nixpkgs.config.cudaSupport = true;

  virtualisation.virtualbox.host = {
    enable = true;
    enableKvm = true;
    addNetworkInterface = false;
  };

  users.extraGroups.vboxusers.members = [ "interceo" ];

  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    trusted-users = [ "root" "interceo" ];
  };

  programs.nix-ld.enable = true;

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };


  nixpkgs.overlays = [
    (final: prev:
     let
       # Пин версии: davinci берётся из закреплённого nixpkgs (см. flake.nix), а не из
       # rolling-инпута. config повторяет глобальный nixpkgs.config (allowUnfree +
       # cudaSupport), иначе это другой инстанс nixpkgs и лишняя пересборка замыкания.
       pkgsDavinci = import nixpkgs-davinci {
         inherit (prev.stdenv.hostPlatform) system;
         config = { allowUnfree = true; cudaSupport = true; };
       };

       davinciPatched = pkgsDavinci.davinci-resolve-studio.override {
	stdenv = prev.stdenv // {
          mkDerivation = args: prev.stdenv.mkDerivation (args // {
            nativeBuildInputs = (args.nativeBuildInputs or []) ++ [ final.perl ];
            postFixup = (args.postFixup or "") + ''
              echo "DAVINCI BINARY PATCH"
              chmod -R u+w $out
		
              perl -pi -e 's/\x03\x00\x89\x45\xFC\x83\x7D\xFC\x00\x74\x11\x48\x8B\x45\xC8\x8B/\x03\x00\x89\x45\xFC\x83\x7D\xFC\x00\xEB\x11\x48\x8B\x45\xC8\x8B/g' $out/bin/resolve || { echo "pattern not found1"; exit 1; }
              perl -pi -e 's/\x74\x11\x48\x8B\x45\xC8\x8B\x55\xFC\x89\x50\x58\xB8\x00\x00\x00/\xEB\x11\x48\x8B\x45\xC8\x8B\x55\xFC\x89\x50\x58\xB8\x00\x00\x00/g' $out/bin/resolve || { echo "pattern not found2"; exit 1; }
	      perl -0777 -pi -e 's/(\x40\x84\xED)\x74(.\xBF\x16\x00\x00\x00\xBE.\x01\x00\x00\xE8)/$1\x75$2/g' $out/bin/resolve || { echo "pattern not found3"; exit 1; }

	      mkdir -p $out/.license
	      echo -e "LICENSE blackmagic davinciresolvestudio 999999 permanent uncounted\n hostid=ANY issuer=CGP customer=CGP issued=28-dec-2023\n akey=0000-0000-0000-0000 _ck=00 sig=\"00\"" > $out/.license/blackmagic.lic                                
            '';
          });
        };
       };
     in {
      # Resolve тащит свой Qt, в котором есть только xcb-плагин (libs/plugins/platforms),
      # а Hyprland выставляет QT_QPA_PLATFORM=wayland глобально. Прибиваем xcb в самом
      # пакете, чтобы работал и запуск из меню; bwrap наследует окружение, так что
      # переменная доезжает внутрь FHS-env.
      davinci-resolve-studio = prev.symlinkJoin {
        name = davinciPatched.name;
        paths = [ davinciPatched ];
        nativeBuildInputs = [ prev.makeWrapper ];
        postBuild = ''
          for prog in $out/bin/*; do
            wrapProgram "$prog" \
              --set QT_QPA_PLATFORM xcb \
              --unset QT_QPA_PLATFORMTHEME
          done
        '';
        inherit (davinciPatched) meta;
        passthru = { unwrapped = davinciPatched; };
      };
     })
     (final: prev:
      let
        pkgsNoCuda = import prev.path {
          inherit (prev.stdenv.hostPlatform) system;
          config.allowUnfree = true;
        };
      in
      {
        firefox-unwrapped = pkgsNoCuda.firefox-unwrapped;
        librewolf-unwrapped = pkgsNoCuda.librewolf-unwrapped;
      })
    ];

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Select internationalisation properties.
  # i18n.defaultLocale = "en_US.UTF-8";
  # console = {
  #   font = "Lat2-Terminus16";
  #   keyMap = "us";
  #   useXkbConfig = true; # use xkb.options in tty.
  # };

  # Enable the X11 windowing system.
  # services.xserver.enable = true;


  

  # Configure keymap in X11
  # services.xserver.xkb.layout = "us";
  # services.xserver.xkb.options = "eurosign:e,caps:escape";

  # Enable CUPS to print documents.
  # services.printing.enable = true;

  # Enable sound.
  programs.gamemode.enable = true;  # services.pulseaudio.enable = true;
  # OR
  services.pipewire = {
     enable = true;
     pulse.enable = true;
     wireplumber.enable = true;
     alsa.enable = true;
     alsa.support32Bit = true;
     jack.enable = true;
  };

  # Enable touchpad support (enabled default in most desktopManager).
  # services.libinput.enable = true;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.interceo = {
     isNormalUser = true;
     extraGroups = [ "wheel" "input" "networkmanager" "libvirtd" ]; # Enable ‘sudo’ for the user.
     packages = with pkgs; [
     pavucontrol       tree
    ];
    shell = pkgs.zsh;
  };

  systemd.user.targets.hyprland-session = {
    description = "Hyprland compositor session";
    bindsTo = [ "graphical-session.target" ];
    wants = [ "graphical-session-pre.target" ];
    after = [ "graphical-session-pre.target" ];
  };

  programs.firefox.enable = true;

  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
  };
  
  programs.hyprland = {
    enable = true;
    xwayland.enable = true;
    package = pkgs.hyprland.overrideAttrs (old: {
      patches = (old.patches or [ ]) ++ [ 
        ./hyprland-noscreenshare.patch ./hyprland-scratch.patch
       ];
    });
  };

  programs.throne = {
    enable = true;
    tunMode.enable = true;
  };

  programs.zsh.enable = true;

  xdg.portal = {
    enable = true;
    extraPortals = [
      pkgs.xdg-desktop-portal-gtk
    ];
  };

  # Create /etc/smb-credentials separately (root:root, mode 0600).
  # Credentials must stay outside this repository and the Nix store.

  fileSystems."/mnt/raid1" = {
    device = "//192.168.0.15/raid1";
    fsType = "cifs";
    options = [
      "credentials=/etc/smb-credentials"
      "uid=1000"
      "gid=100"
      "iocharset=utf8"
      "nofail"
      "x-systemd.automount"
      "x-systemd.idle-timeout=60"
      "x-systemd.device-timeout=5s"
      "x-systemd.mount-timeout=5s"
    ];
  };

  fileSystems."/mnt/win1" = {
    device = "/dev/disk/by-uuid/04EA1A0DEA19FC1C";
    fsType = "ntfs3";
    options = [
      "uid=1000" "gid=100"      # владелец — interceo:users
      "umask=0022"
      "iocharset=utf8"          # кириллица в именах файлов
      "nofail"                  # не ронять загрузку, если диска нет
      "x-systemd.automount"     # монтировать при первом обращении
      "x-systemd.idle-timeout=600"
    ];
  };

  fileSystems."/mnt/win2" = {
    device = "/dev/disk/by-uuid/EEEEF2D2EEF291D7";
    fsType = "ntfs3";
    options = [
      "uid=1000" "gid=100" "umask=0022" "iocharset=utf8"
      "nofail" "x-systemd.automount" "x-systemd.id"
    ];
  };

  # List packages installed in system profile.
  # You can use https://search.nixos.org/ to find more packages (and options).
  environment.systemPackages = with pkgs; [
    vim # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
    i3
    appimage-run
    r2modman
    neovim
    vifm-full
    net-tools
    alacritty
    pixman
    cmake
    gcc
    ninja
    pkg-config
    gcc
    wlroots_0_19
    wayland
    wayland-protocols
    libxkbcommon
    librewolf
    meson
    unzip
    wlopm
    ly
    ntfs3g
    cifs-utils
    wine
    wl-clipboard 
    python3
    postgresql
    nvtopPackages.nvidia
    bind
    p7zip
    zip
    btop
    oh-my-zsh
    blender
    davinci-resolve-studio
    dysk
    xray
    nvd
    pulseaudio
    shadps4
    # pavucontrol
    easyeffects
    dunst
    zsh
    direnv
    git
    wget
    fastfetch
    htop
    # home-manager	
    tor
    killall
    tcpdump
    nftables
    ffmpeg
    yt-dlp
  ];

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 30d";
  };


  fonts = {
    enableDefaultPackages = true;
    
    packages = with pkgs; [
      noto-fonts
      noto-fonts-cjk-sans
      noto-fonts-color-emoji
      liberation_ttf
      fira-code
      fira-code-symbols
      inter
      jetbrains-mono
      dejavu_fonts
      ubuntu-classic
      roboto
    
      # Nerd Fonts (иконки в терминале)
      nerd-fonts.fira-code
      nerd-fonts.jetbrains-mono
    ];

    fontconfig = {
      enable = true;
      
      defaultFonts = {
        serif = [ "Noto Serif" "Liberation Serif" ];
        sansSerif = [ "Inter" "Noto Sans" ];
        monospace = [ "JetBrains Mono" "Fira Code" ];
        emoji = [ "Noto Color Emoji" ];
      };

      # Ключевое — настройка рендеринга
      hinting = {
        enable = true;
        style = "slight";  # none, slight, medium, full
      };

      subpixel = {
        rgba = "rgb";  # rgb, bgr, vrgb, vbgr, none
        lcdfilter = "default";  # default, light, legacy, none
      };

      antialias = true;
    };
  };


  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;
  services.openssh = {
    enable = true;
    ports = [ 4422 ];
    settings = {
      PasswordAuthentication = false;
      PermitRootLogin = "no";
    };
  };

  # Open ports in the firewall.
  networking.firewall.allowedTCPPorts = [ 4422 ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # Copy the NixOS configuration file and link it from the resulting system
  # (/run/current-system/configuration.nix). This is useful in case you
  # accidentally delete configuration.nix.
  # system.copySystemConfiguration = true;

  # This option defines the first version of NixOS you have installed on this particular machine,
  # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
  #
  # Most users should NEVER change this value after the initial install, for any reason,
  # even if you've upgraded your system to a new NixOS release.
  #
  # This value does NOT affect the Nixpkgs version your packages and OS are pulled from,
  # so changing it will NOT upgrade your system - see https://nixos.org/manual/nixos/stable/#sec-upgrading for how
  # to actually do that.
  #
  # This value being lower than the current NixOS release does NOT mean your system is
  # out of date, out of support, or vulnerable.
  #
  # Do NOT change this value unless you have manually inspected all the changes it would make to your configuration,
  # and migrated your data accordingly.
  #
  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
  system.stateVersion = "26.05"; # Did you read the comment?

}

