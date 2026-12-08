# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{ pkgs, inputs, ... }:

{
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
    ];
  nixpkgs.config.allowUnfree = true;

  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    substituters = [
      "https://nix-community.cachix.org"
      "https://cache.numtide.com"
      "https://hyprland.cachix.org"
    ];
    trusted-substituters = ["https://hyprland.cachix.org"];
    trusted-public-keys = [
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
      "hyprland.cachix.org-1:a7pgxzMz7+chwVL3/pzj6jIBMioiJM7ypFP8PwtkuGc="
    ];
    trusted-users = ["zero"];
  };

  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      # Core C/C++ runtime (libstdc++.so.6, libgcc_s.so.1, libgomp)
      stdenv.cc.cc.lib
      # Compression / TLS / general wheel deps
      zlib
      zstd
      xz
      openssl
      # Needed by PyTorch ROCm wheels (libhsa-runtime64 / libamdhip64)
      libdrm
      numactl
      elfutils
      # Needed by ComfyUI / custom nodes (e.g. opencv-python, pillow, media nodes)
      libGL
      glib
      libxcb
      ffmpeg-headless
      # needed by konnect-eda
      gtk3
      gdk-pixbuf
      cairo
      dbus
      webkitgtk_4_1
      libsoup_3
    ];
  };

  nixpkgs.overlays = [
    inputs.niri.overlays.default
    inputs.xwayland-satellite.overlays.default
    (final: prev: {
      wpsoffice-cn =
        let
          unwrapped = prev.wpsoffice-cn.overrideAttrs (oldAttrs: {
            postInstall = (oldAttrs.postInstall or "") + ''
              find $out -name "wpscloudsvr" -type f -exec sh -c '
                rm -f "$1"
                printf "#!/bin/sh\nexit 0\n" > "$1"
                chmod +x "$1"
              ' _ {} \;
            '';
          });
        in
        prev.symlinkJoin {
          name = "${unwrapped.name}-wrapped";
          paths = [ unwrapped ];
          nativeBuildInputs = [ prev.makeWrapper ];
          postBuild = ''
            for bin in "$out"/bin/*; do
              wrapProgram "$bin" \
                --prefix LD_LIBRARY_PATH : "${prev.libxcursor}/lib"
            done
          '';
          inherit (unwrapped) meta;
        };
    })
  ];

  # Use the limine EFI boot loader.
  boot.loader.limine = {
    enable = true;
    enableNg = true;
    secureBoot.enable = true;
    maxGenerations = 2;
    resolution = "1536x960";
  };
  boot.loader.efi.canTouchEfiVariables = true;
  boot.consoleLogLevel = 3;
  boot.kernelParams = [
    "quiet"
    "rd.udev.log_level=3"
    "rd.systemd.show_status=auto"
    "amdgpu.runpm=0"
  ];

  # Use latest kernel.
  boot.kernelPackages = pkgs.linuxPackages_latest;

  networking.hostName = "MYTB14P"; # Define your hostname.

  # Configure network connections interactively with nmcli or nmtui.
  networking.networkmanager.enable = true;

  # Set your time zone.
  time.timeZone = "America/Chicago";

  # security
  security.sudo-rs = {
    enable = true;
    execWheelOnly = true;
  };

  # hardware
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = with pkgs; [
      intel-media-driver
      vpl-gpu-rt
      intel-compute-runtime
    ];
  };
  hardware.bluetooth = {
    enable = true;
  };
  services.adw-bluetooth.enable = true;

  services.upower.enable = true;

  services.tlp = {
    enable = true;
    pd.enable = true;
    settings = {
      CPU_DRIVER_OPMODE_ON_AC = "active";
      CPU_DRIVER_OPMODE_ON_BAT= "active";
      CPU_DRIVER_OPMODE_ON_SAV= "active";

      CPU_SCALING_GOVERNOR_ON_AC = "powersave";
      CPU_SCALING_GOVERNOR_ON_BAT = "powersave";
      CPU_SCALING_GOVERNOR_ON_SAV = "powersave";

      CPU_ENERGY_PERF_POLICY_ON_BAT = "power";
      CPU_ENERGY_PERF_POLICY_ON_AC = "performance";
      CPU_ENERGY_PERF_POLICY_ON_SAV= "power";

      CPU_BOOST_ON_AC=1;
      CPU_BOOST_ON_BAT=1;
      CPU_BOOST_ON_SAV=0;

      CPU_HWP_DYN_BOOST_ON_AC=1;
      CPU_HWP_DYN_BOOST_ON_BAT=1;
      CPU_HWP_DYN_BOOST_ON_SAV=0;

      DISK_DEVICES="nvme1n1";

      # Optional helps save long term battery health
      START_CHARGE_THRESH_BAT0 = 70; # 40 and below it starts to charge
      STOP_CHARGE_THRESH_BAT0 = 80;  # 80 and above it stops charging
    };
  };

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";
  console = {
    font = "Lat2-Terminus16";
    # keyMap = "us";
    useXkbConfig = true; # use xkb.options in tty.
  };
  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";
    fcitx5.addons = with pkgs; [
      fcitx5-rime
    ];
    fcitx5.waylandFrontend = true;
  };
  i18n.extraLocales = [
    "zh_CN.GB18030/GB18030"
    "zh_CN.UTF-8/UTF-8"
  ];

  # Enable the X11 windowing system.
  services.xserver.enable = true;
  services.xserver.videoDrivers = [ "modesetting" ];
  services.udisks2.enable = true;
  services.gvfs.enable = true;

  xdg.portal = {
    enable = true;
    extraPortals = with pkgs; [
      xdg-desktop-portal-gtk
      xdg-desktop-portal-gnome
    ];
  };
  xdg.directories.enable = true;


  programs.git = {
    enable = true;
  };
  programs.localsend = {
    enable = true;
  };
  programs.niri = {
    enable = true;
    package = pkgs.niri;
  };
  programs.hyprland = {
    enable = true;
    package = inputs.hyprland.packages.${pkgs.stdenv.hostPlatform.system}.hyprland;
    portalPackage = inputs.hyprland.packages.${pkgs.stdenv.hostPlatform.system}.xdg-desktop-portal-hyprland;
    withUWSM = true;
  };
  programs.dux-shell = {
    enable = true;
    systemd.enable = true;
    systemd.target = "niri-session.target";
  };
  programs.dux-files = {
    enable = true;
    portal.enable = true;
  };
  programs.dux-search = {
    enable = true;
  };
  services.displayManager.dux-greeter = {
    enable = true;
    compositor.name = "niri";
    compositor.customConfig = ''
      // Disable the "Important Hotkeys" pop-up at startup
      hotkey-overlay {
          skip-at-startup
      }

      // Configure US keyboard layout
      input {
          keyboard {
              xkb {
                  layout "us"
              }
          }
      }

      output "eDP-1" {
          mode "3072x1920"
          scale 2.0
      }

      layout {
          gaps 0
          border {
              off
          }
      }
    '';
    configHome = "/home/zero";
  };

  programs.noctalia = {
    enable = true;
    systemd.enable = true;
    systemd.target = "umbriel-session.target";
  };
  programs.umbriel = {
    enable = true;
  };

  # Configure keymap in X11
  services.xserver.xkb.layout = "us";
  services.xserver.xkb.options = "eurosign:e,caps:escape";

  # Enable CUPS to print documents.
  # services.printing.enable = true;

  # Enable sound.
  # services.pulseaudio.enable = true;
  # OR
  services.pipewire = {
    enable = true;
    pulse.enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
  };
  security.rtkit = {
    enable = true;
  };

  # Enable touchpad support (enabled default in most desktopManager).
  services.libinput.enable = true;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.zero = {
    isNormalUser = true;
    extraGroups = [ "wheel" "video" "render" ]; # Enable ‘sudo’ for the user.
    packages = (with pkgs; [
      tree
      (google-chrome.override {
        commandLineArgs = [
          "--enable-zero-copy"
          "--enable-wayland-ime"
          "--wayland-text-input-version=3"
          "--enable-features=AcceleratedVideoEncoder"
        ];
      })
      qtengine
      papirus-icon-theme
      bibata-cursors
      adw-gtk3
      wechat
      wpsoffice-cn
      mangojuice
      kdePackages.qt6ct
      qtengine
      file-roller
      kicad
      obs-studio
      wl-clipboard
      epiphany
      pnpm
      freerouting
    ]) ++ (with inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}; [
      codex
      chatgpt
      claude-code
      opencode
      antigravity-hub
      dsh
    ]);
    shell = pkgs.brush;
  };

  fonts = {
    enableDefaultPackages = false; # Only install the font packages listed below.
    fontDir.enable = true;
    packages = with pkgs; [
      nerd-fonts.profont
      nerd-fonts.caskaydia-cove
      noto-fonts-cjk-sans
      noto-fonts-cjk-serif
      lxgw-neoxihei
      lxgw-wenkai
      lxgw-wenkai-screen
      lxgw-wenkai-tc
      wqy_microhei
      monaspace
      wqy_zenhei
      google-fonts
      corefonts
      vista-fonts
      vista-fonts-chs
      plangothic
    ];
  };

  # List packages installed in system profile.
  # You can use https://search.nixos.org/ to find more packages (and options).
  environment.systemPackages = with pkgs; [
    vim # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
    wget
    foot
    ghostty
    vulkan-tools
    libva-utils
    xwayland-satellite
    glib
    papirus-icon-theme
    bibata-cursors
    sbctl
    (lib.hiPrio fastStdenv.cc)
    (lib.lowPrio llvmPackages_23.clang)
    llvmPackages_23.lld
    mold
    wild
  ];

  programs.steam = {
    enable = true;
  };
  hardware.steam-hardware.enable = true;

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  programs.mtr.enable = true;
  programs.gnupg.agent = {
    enable = true;
    enableSSHSupport = true;
  };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  services.openssh.enable = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  networking.firewall.enable = false;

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
  system.stateVersion = "27.05"; # Did you read the comment?

}
