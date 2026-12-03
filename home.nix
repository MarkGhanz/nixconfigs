{ pkgs, ... }:

let
  cursorName = "Bibata-Modern-Classic";
  cursorSize = 24;
  cursorPackage = pkgs.bibata-cursors;
in
{
  # Home Manager needs a bit of information about you and the
  # paths it should manage.
  home.username = "zero";
  home.homeDirectory = "/home/zero";

  home.packages = with pkgs; [
    nil
    nixd
  ];

  home.pointerCursor = {
    enable = true;
    package = cursorPackage;
    name = cursorName;
    size = cursorSize;
    x11.enable = true;
  };
  dconf.settings = {
    "org/gnome/desktop/interface" = {
      font-name = "Sans 12";
      document-font-name = "Serif 12";
      monospace-font-name = "Monospace 12";
      cursor-theme = cursorName;
      cursor-size = cursorSize;
      icon-theme = "Papirus";
    };
  };

  qt = {
    enable = true;
    platformTheme.name = "qtengine";
  };


  programs.chromium = {
    enable = true;
    commandLineArgs = [
      "--enable-zero-copy"
      "--enable-wayland-ime"
      "--wayland-text-input-version=3"
      "--enable-features=AcceleratedVideoEncoder"
    ];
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
  };

  xdg.configFile."wechat/fonts.conf".text = ''
    <?xml version="1.0"?>
    <!DOCTYPE fontconfig SYSTEM "urn:fontconfig:fonts.dtd">
    <fontconfig>
      <include>/etc/fonts/fonts.conf</include>

      ${builtins.concatStringsSep "\n" (map (family: ''
        <match target="pattern">
          <test name="family" compare="eq" qual="any">
            <string>${family}</string>
          </test>
          <edit name="family" mode="assign" binding="strong">
            <string>HarmonyOS Sans SC</string>
          </edit>
        </match>
      '') [
        "Microsoft YaHei"
        "Microsoft YaHei UI"
        "PingFang SC"
        "Hiragino Sans GB"
        "Noto Sans CJK SC"
        "Noto Sans SC"
        "SimHei"
      ])}
      <match target="pattern">
        <edit name="weight" mode="assign" binding="strong">
          <const>medium</const>
        </edit>
      </match>
      <match target="pattern">
        <edit name="family" mode="prepend" binding="strong">
          <string>HarmonyOS Sans SC</string>
        </edit>
      </match>
      <selectfont>
        <rejectfont>
          <pattern>
            <patelt name="family">
              <string>Google Sans</string>
            </patelt>
          </pattern>
        </rejectfont>
      </selectfont>
      <selectfont>
        <rejectfont>
          <glob>*/NotoSansCJK-VF.otf.ttc</glob>
        </rejectfont>
      </selectfont>
      <match target="font">
        <edit name="antialias" mode="assign">
          <bool>true</bool>
        </edit>
        <edit name="hinting" mode="assign">
          <bool>false</bool>
        </edit>
        <edit name="rgba" mode="assign">
          <const>none</const>
        </edit>
      </match>
    </fontconfig>
  '';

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
