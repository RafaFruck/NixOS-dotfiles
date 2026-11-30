{
  self,
  inputs,
  ...
}: {
  flake.nixosModules.mySystemConfiguration = {
    config,
    pkgs,
    pkgs-stable,
    ...
  }: let
    sddm-astronaut-pkg = pkgs.sddm-astronaut.override {
      embeddedTheme = "black_hole";
    };
    spicePkgs = inputs.spicetify-nix.legacyPackages.${pkgs.system};
  in {
    imports = [
      self.nixosModules.mySystemHardware
      self.nixosModules.niri
      inputs.home-manager.nixosModules.home-manager
      self.nixosModules.alacritty
      self.nixosModules.kitty
      self.nixosModules.zsh
      self.nixosModules.waybar
      self.nixosModules.fuzzel
      inputs.self.nixosModules.nvim
      self.nixosModules.flatpak
      inputs.spicetify-nix.nixosModules.default
      self.nixosModules.jellyfin
    ];

    _module.args = {
      pkgs-stable = import inputs.nixpkgs-stable {
        system = pkgs.stdenv.hostPlatform.system;
        config.allowUnfree = true;
      };
    };

    services.logind.settings = {
      Login = {
        HandleLidSwitch = "ignore";
        HandleLidSwitchExternalPower = "ignore";
      };
    };

    boot.kernelPackages = pkgs.linuxPackages_latest;
    boot.loader = {
      systemd-boot.enable = false;

      grub = {
        enable = true;
        device = "nodev";
        efiSupport = true;
        useOSProber = false;

        theme = pkgs.stdenv.mkDerivation (finalAttrs: {
          pname = "retro-grub-theme";
          version = "1.0";

          src = pkgs.fetchFromGitHub {
            owner = "octavian451";
            repo = "retro_grub_theme";
            rev = "main";
            hash = "sha256-t4CMeTF5IS1weB6lkuZPExgNB2gYLkM9PlgSzvHdth0=";
          };
          installPhase = ''
                 mkdir -p $out
                 if [ -d "Retro_Grub" ]; then
            cp -r Retro_Grub/* $out/
                 elif [ -d "retro_grub" ]; then
            cp -r retro_grub/* $out/
                 else
            cp -r * $out/
                 fi
          '';
        });
      };
      efi.canTouchEfiVariables = true;
    };

    zramSwap.enable = true;

    networking.hostName = "nixos";
    networking.networkmanager.enable = true;

    networking.firewall = {
      allowedUDPPorts = [54982 48123 39001 45654 44237];
      allowedTCPPorts = [22 9090];
    };

    services.tailscale.enable = true;

    virtualisation.libvirtd.enable = true;
    virtualisation.docker.enable = true;
    programs.virt-manager.enable = true;

    programs.nm-applet.enable = true;

    hardware.bluetooth.enable = true;
    hardware.bluetooth.powerOnBoot = true;

    time.timeZone = "America/Sao_Paulo";

    i18n.defaultLocale = "en_US.UTF-8";
    i18n.extraLocaleSettings = {
      LC_ADDRESS = "pt_BR.UTF-8";
      LC_IDENTIFICATION = "pt_BR.UTF-8";
      LC_MEASUREMENT = "pt_BR.UTF-8";
      LC_MONETARY = "pt_BR.UTF-8";
      LC_NAME = "pt_BR.UTF-8";
      LC_NUMERIC = "pt_BR.UTF-8";
      LC_PAPER = "pt_BR.UTF-8";
      LC_TELEPHONE = "pt_BR.UTF-8";
      LC_TIME = "pt_BR.UTF-8";
    };

    i18n.inputMethod = {
      enable = true;
      type = "fcitx5";
      fcitx5 = {
        addons = [
          pkgs.fcitx5-gtk
          pkgs.kdePackages.fcitx5-qt
          pkgs.qt6Packages.fcitx5-configtool
        ];
        waylandFrontend = true;
      };
    };

    services.displayManager.sddm = {
      enable = false;
      package = pkgs.kdePackages.sddm;
      wayland = {
        enable = true;
        compositor = "kwin";
      };

      theme = "sddm-astronaut-theme";
      extraPackages = with pkgs; [
        sddm-astronaut-pkg
        kdePackages.qtmultimedia
      ];
      settings = {
        Theme.CursorTheme = "phinger-cursors-dark";
        General.GreeterEnvironment = "KWIN_FORCE_SW_CURSOR=1";
      };
    };

    services.displayManager.ly = {
      enable = true;
      settings = {
        animate = true;
        animation = 1;
        bigclock = true;
        clear_password = true;
      };
    };

    xdg.portal = {
      enable = true;
      config.common.default = ["gtk"];
      extraPortals = [pkgs.xdg-desktop-portal-gtk];
    };

    services.xserver = {
      enable = true;
      desktopManager.xterm.enable = false;
      xkb.layout = "br";
      xkb.variant = "";
    };

    services.openssh = {
      enable = true;
      settings.PermitRootLogin = "no";
      settings.PasswordAuthentication = true;
    };

    console.keyMap = "br-abnt2";

    services.printing.enable = true;
    services.pulseaudio.enable = false;
    security.rtkit.enable = true;
    services.pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
    };

    services.power-profiles-daemon.enable = true;

    services.gvfs.enable = true;

    services.udev.extraRules = ''
      SUBSYSTEM=="hidraw", ATTRS{idVendor}=="2dc8", MODE="0666", GROUP="users", TAG+="uaccess"
    '';

    security.pam.services.swaylock = {};

    programs.steam = {
      enable = true;
      gamescopeSession.enable = true;
      gamescopeSession.steamArgs = ["-pipewire-dmabuf"];
      remotePlay.openFirewall = true;
      dedicatedServer.openFirewall = true;
      localNetworkGameTransfers.openFirewall = true;
      extraCompatPackages = [pkgs.proton-ge-bin];
    };

    programs.gamemode.enable = true;

    programs.zsh.enable = true;

    programs.starship = {
      enable = true;
      interactiveOnly = true;
    };

    programs.nix-ld = {
      enable = true;
      libraries = with pkgs; [
        stdenv.cc.cc
        zlib
        glib
      ];
    };

    home-manager = {
      useGlobalPkgs = true;
      useUserPackages = true;
      extraSpecialArgs = {
        inherit inputs self;
        pkgs-stable = import inputs.nixpkgs-stable {
          system = pkgs.stdenv.hostPlatform.system;
          config.allowUnfree = true;
        };
      };
      backupFileExtension = "bak";
      users."rafafruck" = {
        home.username = "rafafruck";
        home.homeDirectory = "/home/rafafruck";
        home.stateVersion = "26.05";
        home.sessionPath = [
          "$HOME/.local/bin"
        ];

        imports = [
          inputs.spicetify-nix.homeManagerModules.default
        ];

        home.pointerCursor = {
          enable = true;
          gtk.enable = true;
          package = pkgs.phinger-cursors;
          name = "phinger-cursors-dark";
          size = 24;
        };

        dconf.settings = {
          "org/gnome/desktop/interface" = {
            color-scheme = "prefer-dark";
            gtk-theme = "adw-gtk3-dark";
          };
        };

        gtk = {
          enable = true;

          theme = {
            name = "adw-gtk3-dark";
            package = pkgs.adw-gtk3;
          };

          iconTheme = {
            name = "Papirus-Dark";
            package = pkgs.papirus-icon-theme;
          };

          font = {
            name = "JetBrainsMono Nerd Font";
            size = 11;
          };
        };

        qt = {
          enable = true;
          platformTheme.name = "gtk3";
          style.name = "adwaita-dark";
        };

        programs.firefox = {
          enable = true;
          profiles.rafafruck = {
            settings = {
              "font.name.monospace.x-western" = "JetBrains Mono Nerd Font";
              "font.name.sans-serif.x-western" = "JetBrains Mono Nerd Font";
              "font.name.serif.x-western" = "JetBrains Mono Nerd Font";
              "font.default.x-western" = "JetBrains Mono Nerd Font";
            };
          };
        };

        programs.librewolf = {
          enable = true;
        };

        dconf.settings = {
          "org/gnome/desktop/interface" = {
            font-name = "JetBrainsMono Nerd Font 11";
            document-font-name = "JetBrainsMono Nerd Font 11";
            monospace-font-name = "JetBrainsMono Nerd Font Monospace 11";
          };
        };

        home.packages = with pkgs; [
          vim
          wget
          git
          git-lfs
          kitty
          neovim
          xwayland-satellite
          alacritty
          fuzzel
          libnotify
          swaybg
          fetch
          cmatrix
          sl
          fortune
          cowsay
          eza
          obsidian
          cava
          brightnessctl
          file
          psmisc
          thunar-archive-plugin
          pavucontrol
          awww
          waybar
          yazi
          ripgrep
          spotify-player
          gnome-disk-utility
          intel-gpu-tools
          mangohud
          protonup-ng
          arduino-cli
          arduino-language-server
          jq
          playerctl
          zathura
          texliveFull
          xclicker
          y-cruncher
          exfat
          veracrypt
          parted
          tty-clock
          qalculate-gtk
          libqalculate
          spotify-cli-linux
          ibus
          bat
          fastfetch
          uv
          quickshell
          jellyfin-desktop
          unzip
          (prismlauncher.override {
            jdks = [jdk8 jdk17 jdk21 jdk25];
            additionalLibs = [libxkbcommon];
          })
          blender
          thunar
          calibre
          wl-clipboard
          chromium
          bottles
          gcc
          gnome-boxes
        ];

        programs.gh = {
          enable = true;
          settings = {
            git_protocol = "ssh";
          };
        };

        programs.spicetify = {
          enable = true;

          enabledCustomApps = with spicePkgs.apps; [
            marketplace
            lyricsPlus
          ];

          theme = spicePkgs.themes.text;
          colorScheme = "TokyoNight";

          enabledExtensions = with spicePkgs.extensions; [
            adblock
            shuffle
          ];
        };

        programs.obs-studio = {
          enable = true;
          plugins = [
            # If I wanted plugins
          ];
        };

        programs.pay-respects = {
          enable = true;
          options = ["--alias" "fuck"];
        };

        programs.swaylock = {
          enable = true;
          package = pkgs.swaylock-effects;
          settings = {
            color = "000000";

            # Clock
            clock = true;
            timestr = "%H:%M";
            datestr = "";
            font = "JetBrains Mono Nerd Font";
            font-size = 100;
            text-color = "c0caf5ff";

            # Ring geometry (fits cleanly around the 100px clock)
            indicator = true;
            indicator-radius = 190;
            indicator-thickness = 6;
            line-color = "00000000";
            separator-color = "00000000";

            # 1. Idle state (subtle dark ring, or use "00000000" to hide until typing)
            inside-color = "00000000";
            ring-color = "292e42ff";

            # 2. Typing & Backspace flashes
            key-hl-color = "7aa2f7ff"; # Blue flash per keypress
            bs-hl-color = "f7768eff"; # Red flash on backspace

            # 3. Cleared buffer (Esc / Ctrl+U)
            inside-clear-color = "00000000";
            ring-clear-color = "e0af68ff"; # Yellow ring
            text-clear-color = "00000000";

            # 4. Checking password (Enter)
            inside-ver-color = "00000000";
            ring-ver-color = "9ece6aff"; # Green ring
            text-ver-color = "00000000";

            # 5. Wrong password
            inside-wrong-color = "00000000";
            ring-wrong-color = "f7768eff"; # Red ring
            text-wrong-color = "f7768eff";
          };
        };

        services.playerctld.enable = true;

        services.udiskie = {
          enable = true;
          tray = "auto";
        };

        services.swayidle = {
          enable = true;
          events = [
            {
              event = "before-sleep";
              command = "${pkgs.swaylock-effects}/bin/swaylock -f";
            }
            {
              event = "lock";
              command = "${pkgs.swaylock-effects}/bin/swaylock -f";
            }
          ];

          timeouts = [
            {
              timeout = 1800;
              command = "${pkgs.swaylock-effects}/bin/swaylock -f";
            }
            {
              timeout = 1801;
              command = "${pkgs.niri}/bin/niri msg action power-off-monitors";
            }
          ];
        };
      };
    };

    users.users."rafafruck" = {
      isNormalUser = true;
      description = "Rafael Fruck Dutra";
      extraGroups = [
        "networkmanager"
        "wheel"
        "dialout"
        "libvirtd"
        "docker"
        "video"
        "render"
      ];
    };

    nix.settings.experimental-features = ["nix-command" "flakes"];
    programs.gamescope = {
      enable = true;
    };
    services.flatpak.enable = true;

    nixpkgs.config = {
      allowUnfree = true;
    };

    fonts.packages = [
      (builtins.path {
        name = "Fonts";
        path = ../../features/fonts/extracted;
      })
    ];

    environment.systemPackages = with pkgs; [
      sddm-astronaut-pkg
      phinger-cursors
    ];

    security.wrappers.btop = {
      owner = "root";
      group = "root";
      source = "${pkgs.btop}/bin/btop";
      capabilities = "cap_sys_admin+ep";
    };

    fonts.fontconfig = {
      enable = true;
      defaultFonts = {
        monospace = ["JetBrainsMono Nerd Font"];
        sansSerif = ["JetBrainsMono Nerd Font"];
        serif = ["JetBrainsMono Nerd Font"];
      };
    };

    hardware.graphics.enable = true;
    hardware.graphics.enable32Bit = true;
    hardware.graphics.extraPackages = with pkgs; [
      intel-media-driver
      intel-vaapi-driver
      libvdpau-va-gl
      libva-vdpau-driver
      vulkan-loader
      vulkan-validation-layers
    ];

    security.wrappers.intel_gpu_top = {
      owner = "root";
      group = "root";
      capabilities = "cap_perfmon+ep";
      source = "${pkgs.intel-gpu-tools}/bin/intel_gpu_top";
    };

    systemd.user.services.battery-monitor = {
      description = "Custom Niri Battery Monitor";
      wantedBy = ["graphical-session.target"];
      partOf = ["graphical-session.target"];

      script = ''
        NOTIFIED_5=false

        while true; do
          if [ -d /sys/class/power_supply/BAT0 ]; then
            BAT_CAP=$(cat /sys/class/power_supply/BAT0/capacity)
            BAT_STAT=$(cat /sys/class/power_supply/BAT0/status)

            if [ "$BAT_STAT" = "Discharging" ]; then

              # 1% Trigger: Critical popup and suspend after 3 seconds
              if [ "$BAT_CAP" -le 1 ]; then
                ${pkgs.libnotify}/bin/notify-send -u critical -t 3000 "CRITICAL BATTERY" "Connect charger! Suspending in 3 seconds..."
                sleep 3

                # Double-check status: if still discharging, suspend
                if [ "$(cat /sys/class/power_supply/BAT0/status)" = "Discharging" ]; then
                  systemctl suspend
                fi

              # 5% Trigger: Notify once
              elif [ "$BAT_CAP" -le 5 ]; then
                if [ "$NOTIFIED_5" = false ]; then
                  ${pkgs.libnotify}/bin/notify-send -u critical "Low Battery" "Battery dropped to 5%. Plug in your charger."
                  NOTIFIED_5=true
                fi
              fi

            else
              # Reset the 5% notification flag if the charger is plugged in
              NOTIFIED_5=false
            fi
          fi
          sleep 10
        done
      '';
    };

    system.stateVersion = "26.05";
  };
}
