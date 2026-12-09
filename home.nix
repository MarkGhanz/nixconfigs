{ pkgs, lib, inputs, ... }:

let
  cursorName = "Bibata-Modern-Classic";
  cursorSize = 24;
  cursorPackage = pkgs.bibata-cursors;

  # Replace only the matched generic family, preserving explicit application fonts.
  fontRule = family: lang: fonts: ''
    <match target="pattern">
      <test name="family" compare="eq"><string>${family}</string></test>
      ${lib.optionalString (lang != null) ''
        <test name="lang" compare="contains"><string>${lang}</string></test>
      ''}
      <edit name="family" mode="assign" binding="strong">
        ${lib.concatMapStrings (font: "<string>${font}</string>") fonts}
      </edit>
    </match>
  '';
  # Specific language rules run first and consume the generic family.
  serifRules =
    lib.concatMapStrings
      (lang: fontRule "serif" lang [ "LXGW WenKai TC" ])
      [ "zh-hant" "zh-tw" "zh-hk" "zh-mo" ]
    + lib.concatMapStrings
      (lang: fontRule "serif" lang [ "LXGW WenKai GB" ])
      [ "ja" "ko" ]
    + fontRule "serif" null [ "LXGW Bright GB" "LXGW WenKai GB" ];
  sansRules =
    lib.concatMapStrings
      (lang: fontRule "sans-serif" lang [ "Noto Sans CJK TC" "HarmonyOS Sans TC" ])
      [ "zh-hant" "zh-tw" "zh-hk" "zh-mo" ]
    + fontRule "sans-serif" null [ "HarmonyOS Sans SC" "LXGW Neo XiHei Plus" ];
  monoRules =
    lib.concatMapStrings
      (lang: fontRule "monospace" lang [ "ProFont IIx Nerd Font" "LXGW Bright Code GB NF" ])
      [ "zh-hant" "zh-tw" "zh-hk" "zh-mo" ]
    + fontRule "monospace" null [ "ProFont IIx Nerd Font" "Monaspace Argon NF" ];
in
{
  # Home Manager needs a bit of information about you and the
  # paths it should manage.
  home.username = "zero";
  home.homeDirectory = "/home/zero";

  imports = [ inputs.mangowm.hmModules.mango ];

  home.packages = with pkgs; [
    nil
    nixd
    rustup
  ];

  home.sessionPath = [
    "$HOME/.cargo/bin"
    "$HOME/.local/bin"
  ];

  home.pointerCursor = {
    enable = true;
    package = cursorPackage;
    name = cursorName;
    size = cursorSize;
    x11.enable = true;
  };

  gtk = {
    enable = true;
    cursorTheme = {
      name = cursorName;
      size = cursorSize;
      package = cursorPackage;
    };
    font = {
      name = "Google Sans";
      package = pkgs.google-fonts;
      size = 12;
    };
    gtk3.iconTheme = {
      name = "Papirus";
      package = pkgs.papirus-icon-theme;
    };
    gtk4.iconTheme = {
      name = "Papirus";
      package = pkgs.papirus-icon-theme;
    };
  };

  qt = {
    enable = true;
    platformTheme.name = "qtengine";
  };

  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";
    fcitx5.addons = with pkgs; [
      fcitx5-rime
      fcitx5-gtk
    ];
    fcitx5.waylandFrontend = true;
  };
  wayland.windowManager.mango = {
    enable = true;
  };

  programs.bash = {
    enable = true;
    initExtra = ''
      eval "$(starship init bash)"
    '';
  };

  programs.git = {
    enable = true;
    lfs.enable = true;
    settings = {
      user = {
        name = "Mark Zhang";
        email = "mark285714@gmail.com";
      };
    };
  };

  programs.gh = {
    enable = true;
    # Optional: Install gh extensions from nixpkgs
    extensions = with pkgs; [
      gh-dash
      gh-markdown-preview
    ];

    # Optional: Configure gh settings (writes to ~/.config/gh/config.yml)
    settings = {
      git_protocol = "ssh";
      prompt = "enabled";
      aliases = {
        co = "pr checkout";
        pv = "pr view";
      };
    };
  };

  programs.uv = {
    enable = true;
    python = {
      prune = true;
      default = [
        "3.14"
      ];
      versions = [
        "3.14"
        "3.14t"
        "3.10"
      ];
    };
  };

  programs.starship = {
    enable = true;
    enableBashIntegration = true;
    presets = [
      "nerd-font-symbols"
    ];
  };

  programs.zed-editor = {
    enable = true;
  };

  fonts.fontconfig = {
    enable = true;
    antialiasing = true;
    hinting = "slight";
    subpixelRendering = "rgb";
    # Own all selection rules here; do not also set defaultFonts in NixOS/HM.
    configFile."font-preferences" = {
      enable = true;
      priority = 45;
      text = ''
        <?xml version="1.0"?>
        <!DOCTYPE fontconfig SYSTEM "urn:fontconfig:fonts.dtd">
        <fontconfig>
          ${serifRules}
          ${sansRules}
          ${monoRules}
          ${fontRule "system-ui" null [ "Google Sans" ]}
        </fontconfig>
      '';
    };
  };

  # This value determines the Home Manager release that your
  # configuration is compatible with. This helps avoid breakage
  # when a new Home Manager release introduces backwards
  # incompatible changes.
  #
  # You can update Home Manager without changing this value. See
  # the Home Manager release notes for a list of state version
  # changes in each release.
  home.stateVersion = "27.05";

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;
}
