{
  config,
  pkgs,
  lib,
  username,
  mysecrets,
  ...
}:
let
  zsxh-emacs =
    (pkgs.emacs-git.override {
      withNativeCompilation = false;
    }).overrideAttrs
      (old: {
        # 仅移除 mps 依赖，保留 --with-mps 标志
        buildInputs = lib.lists.remove pkgs.mps (old.buildInputs or [ ]);

        # https://github.com/natrys/whisper.el/wiki/MacOS-Configuration#grant-emacs-permission-to-use-mic
        # Grant Emacs permission to use Mic
        postPatch = old.postPatch or "" + ''
                sed -i.bak '/^<dict>/a\
          	<!-- Microphone access -->\
          	<key>NSMicrophoneUsageDescription</key>\
          	<string>Emacs requires permission to access the Microphone.</string>\
          ' nextstep/templates/Info.plist.in
        '';
      });
in
{
  imports = [
  ];

  home = {
    username = username;
    homeDirectory = "/Users/${username}";
    stateVersion = "25.05";
  };

  home.packages =
    with pkgs;
    [
      # emacs
      ((emacsPackagesFor zsxh-emacs).emacsWithPackages (
        epkgs: with epkgs; [
          # vterm
          # pdf-tools
          # (melpaPackages.telega) # 强制使用 melpa 版 telega，而不是 melpa-stable 版的
          # treesit-grammars.with-all-grammars
          (treesit-grammars.with-grammars (
            p: builtins.attrValues (removeAttrs p [ "tree-sitter-cuda" ])
          ))
          # jupyter
        ]
      ))
      # emacsPackages.telega
      (emacsPackagesFor zsxh-emacs).melpaPackages.telega

      # program languages
      # clojure
      go
      nodejs
      # typescript
      bun
      python3
      uv

      # lsp servers
      nixd
      nixfmt
      lua-language-server
      ty
      pyrefly
      ruff # python linter
      black # python formatter
      typescript-language-server
      vscode-langservers-extracted # HTML/CSS/JSON/ESLint language servers
      yaml-language-server
      # jdt-language-server
      # clojure-lsp
      gopls
      go-tools # Collection of tools and libraries for working with Go code, including linters and static analysis
      gofumpt # Stricter gofmt
      delve
      gomodifytags
      gotests
      # (pkgs.callPackage ./pkgs/go/reftools.nix { }) # fillstruct
      # (pkgs.callPackage ./pkgs/go/impl.nix { }) # impl
      govulncheck
      # moonbit-bin.lsp.latest
      neocmakelsp

      # devtools
      jq
      yq-go
      act
      buildpack
      kubernetes-helm
      # minikube
      # k3d
      k9s
      kubectl
      lazydocker
      maven
      pnpm
      mkcert
      termshark
      # iredis
      ffmpegthumbnailer # Lightweight video thumbnailer
      epub-thumbnailer
      vips
      mediainfo # Supplies technical and tag information about a video or audio file
      imagemagick # Software suite to create, edit, compose, or convert bitmap images
      libsixel # SIXEL library for console graphics, and converter programs, Roughly 2.2x smaller payloads and ~10x faster than ImageMagick
      poppler-utils # PDF rendering library
      _7zz # Programs provided: 7zz, Command line archiver utility
      fd
      bat # Cat(1) clone with syntax highlighting and Git integration
      xclip # Tool to access the X clipboard from a console application
      ripgrep
      gh # GitHub CLI tool
      zizmor # Tool for finding security issues in GitHub Actions setups
      htop
      btop
      fastfetch
      git-extras # GIT utilities -- repo summary, repl, changelog population, author commit percentages and more
      git-lfs # Git extension for versioning large files
      difftastic
      age # Modern encryption tool with small explicit keys
      yazi # terminal file manager written in Rust
      lazygit # A simple terminal UI for git commands
      lazysql # A cross-platform TUI database management tool written in Go.
      ffmpeg
      eza # A modern replacement for ‘ls’.
      # nix-index # Programs provided: nix-channel-index, nix-index, nix-locate
      hurl # Command line tool that performs HTTP requests defined in a simple plain text format
      # unrar
      hugo # Fast and modern static website engine
      # zsh-history-to-fish
      grpcurl
      # harlequin # The SQL IDE for Your Terminal.
      # mermaid-cli # FIXME: broken mmdc
      tokei # count code
      yt-dlp
      go-grip # Preview Markdown files locally
      eask-cli # CLI for building, runing, testing, and managing your Emacs Lisp dependencies
      witr # Command-line tool to find out why processes are running
      jujutsu # aka. jj. A Git-compatible version control system
      hyperfine # A command-line benchmarking tool
      graphviz
      cloudflared # Client for various Cloudflare services, including Tunnel, Access, and DNS over HTTPS
      android-tools

      # protobuf tools
      protobuf
      buf

      # nix tools
      nh # https://github.com/nix-community/nh
      hydra-check # https://github.com/nix-community/hydra-check

      # doc
      # calibre # darwin broken
      pandoc

      # gui apps
      # firefox-devedition-unwrapped
      # google-chrome
      brave
      # jetbrains.idea
      # kanata # TODO: cross-platform software keyboard remapper for Linux, macOS and Windows
      # dbeaver-bin
      # kotatogram-desktop
    ]
    ++ lib.optionals stdenv.hostPlatform.isDarwin [
      # NOTE: Add "nix" to the "allow full disk access" security list if the build fails
      # with 'Operation not permitted' for some packages
      # utm # virtual machine
      # vfkit # Simple command line tool to start VMs through the macOS Virtualization framework
      # lima
      # tart # macOS and Linux VMs on Apple Silicon to use in CI and other automations
    ]
    ++ lib.optionals stdenv.hostPlatform.isLinux [
      wireshark
      docker
      docker-compose
      redisinsight
      telegram-desktop

      # game
      # ryubing # Nintendo Switch Emulator

      # gns3-gui # Network Simulator
    ]
    ++ [
      # self-hosted
      searxng # A privacy-respecting, hackable metasearch engine
    ]
    ++ [
      # ai tools
      # herdr # Agent multiplexer that lives in your terminal
      obscura # Headless browser for AI agents and web scraping
      rtk # High-performance CLI proxy that cuts up to 90% of the bash output your agent reads
      # llama-cpp
      codebase-memory-mcp

      claude-code
      # claude-agent-acp
      codex
      # codex-acp
      pi-coding-agent
      opencode

      # ai tools from llm-agents.nix
      llm-agents.dsh
      # llm-agents.claude-code
      # llm-agents.claude-agent-acp
      # llm-agents.codex
      # llm-agents.codex-acp
      # llm-agents.opencode
      # llm-agents.pi

      # (pkgs.callPackage ./pkgs/deepseek-harness/package.nix { })
    ];

  home.file = {
    ".authinfo.age".source = "${mysecrets}/.authinfo.age";
    # tree-sitter subdirectory of the directory specified by user-emacs-directory
    # ".emacs.d/tree-sitter".source = "${(pkgs.emacsPackagesFor zsxh-emacs).treesit-grammars.with-all-grammars}/lib";
  };

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;

  # `programs.git` will generate the config file: ~/.config/git/config
  # to make git use this config file, `~/.gitconfig` should not exist!
  #
  #    https://git-scm.com/docs/git-config#Documentation/git-config.txt---global
  home.activation.removeExistingGitconfig = lib.hm.dag.entryBefore [ "checkLinkTargets" ] ''
    rm -f ${config.home.homeDirectory}/.gitconfig
  '';

  home.sessionVariables = {
    # mirrors
    HF_ENDPOINT = "https://hf-mirror.com"; # huggingface 国内镜像

    # Java runtimes
    # JAVA_8_HOME = "${pkgs.jdk8}";
    # JAVA_11_HOME = "${pkgs.jdk11}";
    # JAVA_17_HOME = "${pkgs.jdk17}";
    # JAVA_21_HOME = "${pkgs.jdk21}";
    JAVA_25_HOME = "${pkgs.jdk25}";

    # Go
    GOPROXY = "https://goproxy.cn,direct";
    GOPATH = "${config.home.homeDirectory}/.local/share/go";
    GOROOT = "${pkgs.go}/share/go";

    # MoonBit
    MOONBIT_INSTALL_VERSION = "nightly";

    # Others
    DYLD_FALLBACK_LIBRARY_PATH = "${pkgs.ffmpeg.lib}/lib";
  };

  # NOTE: https://mynixos.com/home-manager/options/programs.mise
  programs = {
    git = {
      enable = true;
      lfs.enable = true;

      settings = {
        user = {
          name = username;
          email = "bnbvbchen@gmail.com";
        };
        core = {
          quotepath = false;
        };
        merge = {
          conflictstyle = "zdiff3";
        };
        diff = {
          colorMoved = "default";
        };
        http = {
          "https://github.com" = {
            proxy = "socks5h://127.0.0.1:1080";
          };
          "https://codeberg.org" = {
            proxy = "socks5h://127.0.0.1:1080";
          };
          "https://gitlab.com" = {
            proxy = "socks5h://127.0.0.1:1080";
          };
          "https://192.168.11.194" = {
            sslVerify = false;
          };
        };
      };
    };

    jujutsu = {
      enable = true;
      settings = {
        user = {
          name = username;
          email = "bnbvbchen@gmail.com";
        };
      };
    };

    fish = {
      enable = true;
      interactiveShellInit = ''
        if test -d (brew --prefix)"/share/fish/completions"
            set -p fish_complete_path (brew --prefix)/share/fish/completions
        end

        if test -d (brew --prefix)"/share/fish/vendor_completions.d"
            set -p fish_complete_path (brew --prefix)/share/fish/vendor_completions.d
        end

        # if type -q orbctl
        #     orbctl completion fish | source
        # end
      '';
      loginShellInit = '''';
      shellInit = ''
        set -g fish_greeting
        # fish_add_path -ga ~/.orbstack/bin
        fish_add_path -ga ~/.kiri/bin
        fish_add_path -ga ~/.local/bin
        fish_add_path -ga "$HOME/.moon/bin"

        # 定义一个辅助函数来安全设置环境变量
        function __load_env_file -a file_path
            if not test -f "$file_path"
                # echo "错误: 文件不存在: $file_path" >&2
                # return 1
                return 0
            end
            # 不支持行内注释
            while read -l line
                set line (string trim $line)
                if test -z "$line"; or string match -q '#*' $line
                    continue
                end
                set -l parts (string split -m 1 "=" -- $line)
                set -l key (string trim $parts[1])
                set -l value ""
                if test (count $parts) -ge 2
                    set value (string trim $parts[2])
                end
                if test -z "$key"
                    continue
                end
                if string match -qr '^".*"$' $value
                    set value (string sub -s 2 -e -1 $value)
                else if string match -qr "^'.*'\$" $value
                    set value (string sub -s 2 -e -1 $value)
                end
                set -gx $key $value
            end < "$file_path"
        end

        # 调用函数加载所有的 Key
        __load_env_file "${config.age.secrets.secrets-env.path}"

        # 用完后擦除函数定义，保持环境干净
        functions -e __load_env_file

      '';
      shellAliases = {
        ls = "ls --color=auto --group-directories-first";
        ll = "ls -lh";
        la = "ls -a";
        pn = "pnpm";
        pnx = "pnpm dlx";
        # mg = "mvn archetype:generate";
        # shttp = "export http_proxy=http://127.0.0.1:1080/; export https_proxy=http://127.0.0.1:1080/;";
        # uhttp = "unset http_proxy; unset https_proxy;";
      };
    };

    # Cross-Shell Prompt
    starship = {
      enable = true;
      settings = {
        add_newline = false;
        directory = {
          truncation_length = 3;
          fish_style_pwd_dir_length = 2;
        };
      };
    };

    # Fast cd command that learns your habits
    zoxide = {
      enable = true;
    };

    # terminal
    kitty = {
      enable = false;
      themeFile = "Doom_One";
      shellIntegration.mode = "no-cursor";
      settings = {
        font_family = "Fira Code";
        font_size = 16;
        cursor_shape = "block"; # 光标形状：beam、block 或 underline
        cursor_blink_interval = 0; # 禁止光标闪烁
        macos_option_as_alt = "both"; # Don't break any Alt+Key keyboard shortcuts
        allow_remote_control = "socket-only"; # password, socket-only, socket, no, yes
        listen_on = "unix:/tmp/mykitty";
      };
    };

    ghostty = {
      enable = true;
      package = if pkgs.stdenv.hostPlatform.isDarwin then pkgs.ghostty-bin else pkgs.ghostty;
      settings = {
        theme = "Doom One";
        font-family = "Fira Code";
        font-size = 16;
        shell-integration-features = "no-cursor";
        cursor-style = "block";
        cursor-style-blink = false;
        macos-option-as-alt = true;
      };
    };

    tmux = {
      enable = true;
      baseIndex = 1; # 窗口编号从1开始
      clock24 = true;
      escapeTime = 50; # ms
      prefix = "M-`";
      terminal = "screen-256color";
      mouse = true; # 启用鼠标支持
      keyMode = "vi";
      # plugins = with pkgs; [
      #   tmuxPlugins.resurrect
      # ];
      extraConfig = ''
        # 设置状态栏
        # https://unix.stackexchange.com/questions/308094/print-a-256-color-test-pattern-in-the-terminal
        # [The Perfect Tmux Statusbar: Custom Theming and Styling | Tmux from Scratch Part 2](https://www.youtube.com/watch?v=WwRljAR9N30)
        # https://github.com/jakobwesthoff/tmux-from-scratch
        set -g automatic-rename on
        set -g status-left "#[fg=#F5F5DC,bg=#808000,bold] #S #[default]"
        set -g status-right "#h %Y-%m-%d %H:%M %a"
        # set -g status-justify centre
        set -g status-left-length 20
        set -g window-status-current-style "bg=yellow"
        set -g window-status-current-format " #I:#W "
        set -g window-status-format " #I:#W "
        set -g window-status-separator ""
        set -g extended-keys always

        # 绑定快捷键
        bind c new-window -c "#{pane_current_path}"
        bind / split-window -h -c "#{pane_current_path}"
        bind - split-window -v -c "#{pane_current_path}"
        unbind '"' # 取消默认的水平分割快捷键
        unbind %   # 取消默认的垂直分割快捷键

        # 用于在窗格（pane）之间快速切换
        bind h select-pane -L
        bind l select-pane -R
        bind k select-pane -U
        bind j select-pane -D

        # Platform-specific copy commands
        ${
          if pkgs.stdenv.hostPlatform.isDarwin then
            ''
              bind-key -T copy-mode-vi Enter send -X copy-pipe "pbcopy"
            ''
          else
            ''
              bind-key -T copy-mode-vi Enter send -X copy-pipe "xclip -i -selection clipboard"
            ''
        }

        bind R source-file ~/.config/tmux/tmux.conf \; display-message "tmux.conf reloaded!"
      '';
    };

    # FIXME: https://github.com/NixOS/nixpkgs/issues/507531
    direnv = {
      enable = true;
      nix-direnv.enable = true;
      stdlib = ''
        layout_uv() {
            if [[ -d ".venv" ]]; then
                VIRTUAL_ENV="$(pwd)/.venv"
            fi

            if [[ -z $VIRTUAL_ENV || ! -d $VIRTUAL_ENV ]]; then
                log_status "No virtual environment exists. Executing \`uv venv\` to create one."
                uv venv
                VIRTUAL_ENV="$(pwd)/.venv"
            fi

            PATH_add "$VIRTUAL_ENV/bin"
            export UV_ACTIVE=1  # or VENV_ACTIVE=1
            export VIRTUAL_ENV
        }
      '';
    };

    # set JAVA_HOME
    java = {
      enable = true;
      package = pkgs.jdk25;
    };

    # firefox = {
    #   enable = true;
    #   package = pkgs.firefox-devedition-unwrapped;
    #   languagePacks = ["zh-CN"];
    # };

    mpv = {
      enable = true;
      package = pkgs.mpv-unwrapped;
      bindings = {
        LEFT = "seek -5 exact";
        RIGHT = "seek 5 exact";
      };
      config = {
        hr-seek = "yes";
      };
    };

    obs-studio = {
      enable = pkgs.stdenv.hostPlatform.isLinux;
      plugins = [ ];
    };
  };

  # mirror
  xdg.configFile."pip/pip.conf".text = ''
    [global]
    index-url = https://pypi.tuna.tsinghua.edu.cn/simple
    format = columns
  '';
  home.file.".npmrc".text = ''
    registry=https://registry.npmmirror.com
  '';
  # 国内的 Docker Hub 镜像加速器
  # https://gist.github.com/y0ngb1n/7e8f16af3242c7815e7ca2f0833d3ea6
  # https://github.com/DaoCloud/public-image-mirror
  # home.file.".orbstack/config/docker.json".text = ''
  #   {
  #     "registry-mirrors": [
  #       "https://docker.m.daocloud.io"
  #     ]
  #   }
  # '';

}
