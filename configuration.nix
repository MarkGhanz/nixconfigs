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
      "https://cache.lantian.pub/lantian"
    ];
    trusted-public-keys = [
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
      "lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ="
    ];
  };

  # Use the limine EFI boot loader.
  boot.loader.limine = {
    enable = true;
    enableNg = true;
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
  boot.kernelPackages = pkgs.cachyosKernels.linuxPackages-cachyos-latest-lto-x86_64-v3;

  networking.hostName = "MYTB14P"; # Define your hostname.

  # Configure network connections interactively with nmcli or nmtui.
  networking.networkmanager.enable = true;

  # Set your time zone.
  time.timeZone = "America/Chicago";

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
  nixpkgs.config.rocmSupport = true;

  services.upower.enable = true;

  services.tlp = {
    enable = true;
    settings = {
      CPU_SCALING_GOVERNOR_ON_AC = "powersave";
      CPU_SCALING_GOVERNOR_ON_BAT = "powersave";

      CPU_ENERGY_PERF_POLICY_ON_BAT = "power";
      CPU_ENERGY_PERF_POLICY_ON_AC = "performance";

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
  };

  # Enable the X11 windowing system.
  services.xserver.enable = true;
  services.xserver.videoDrivers = [ "modesetting" ];

  xdg.portal = {
    enable = true;
    extraPortals = with pkgs; [
      xdg-desktop-portal-gtk
      xdg-desktop-portal-gnome
    ];
  };


  programs.git = {
    enable = true;
  };
  programs.niri = {
    enable = true;
    package = inputs.niri.packages.${pkgs.stdenv.hostPlatform.system}.niri;
  };
  programs.dux-shell = {
    enable = true;
    systemd.enable = true;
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
      # wechat
      wpsoffice-cn
      mangojuice
      kdePackages.qt6ct
      qtengine
      file-roller
    ]) ++ (with inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}; [
      chatgpt
      claude-code
      opencode
      antigravity-hub
    ]);
    shell = pkgs.brush;
  };

  fonts = {
    enableDefaultPackages = true;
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
      wqy_zenhei
      google-fonts
      # corefonts
      # vista-fonts
      # vista-fonts-chs
    ];
    fontconfig = {
      enable = true;
      hinting.enable = true;
      subpixel.rgba = "rgb";
      defaultFonts = {
        serif = [ "PT Serif" "LXGW WenKai" "LXGW Wenkai TC" "Noto Serif CJK SC" ];
        sansSerif = [ "Google Sans Flex" "HarmonyOS Sans SC" "LXGW Neo XiHei" ];
        monospace = [ "ProFont IIx Nerd Font Mono" "WenQuanYi Micro Hei Mono" ];
      };
    };
  };

  services.flatpak.enable = true;
  services.flatpak.packages = [
    { appId = "com.tencent.WeChat"; origin = "flathub";  }
  ];

  # programs.firefox.enable = true;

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
    udisks2
    gvfs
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
