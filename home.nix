{
  config,
  pkgs,
  ...
}: {
  nixpkgs = {
    config = {
      allowUnfree = true;
      # allowUnfreePredicate can be used to only allow specific packages
      # allowUnfreePredicate = pkg: builtins.elem (lib.getName pkg) [ "package-name" ];
    };
  };

  # Home Manager needs a bit of information about you and the paths it should
  # manage.
  home.username = "danl";
  home.homeDirectory = "/Users/danl";
  home.stateVersion = "25.11"; # Please read the comment before changing.
  home.packages = with pkgs; [
    # (pkgs.nerdfonts.override { fonts = [ "FantasqueSansMono" ]; })
    # (pkgs.writeShellScriptBin "my-hello" ''
    #   echo "Hello, ${config.home.username}!"
    # '')
    git
    git-lfs
    curl
    which
    cmake
    ninja
    eza
    just
    glow
    lazygit
    fd

    vscode
    helix
    claude-code
    meld
    serie
  ];

  # Shared across zsh and bash so `nix develop` (which always launches bash,
  # since nixpkgs' stdenv setup sets SHELL=bash) sees the same aliases.
  home.shellAliases = {
    ls = "eza --color=auto";
    ll = "ls -lF";
  };

  programs.zsh = {
    enable = true;
    enableCompletion = true;

    # Carried over from the old ~/.zshenv
    envExtra = ''
      [ -f "$HOME/.cargo/env" ] && . "$HOME/.cargo/env"
      if JAVA_HOME=$(/usr/libexec/java_home 2>/dev/null); then
        export JAVA_HOME
        path=("$JAVA_HOME/bin" $path)
      fi
    '';

    initContent = ''
      # Ensure auto-wrap (margin mode) is enabled
      tput smam 2>/dev/null || true

      # Carried over from the old ~/etc/profile.sh
      path=(
        /usr/local/opt/coreutils/libexec/gnubin
        "$HOME/.rubies/ruby-3.1.1/bin"
        $path
        /usr/local/sbin
        "$HOME/etc/scripts"
        "$HOME/go/bin"
      )

      e() { nohup "${pkgs.emacs}/Applications/Emacs.app/Contents/MacOS/Emacs" "$@" >/dev/null 2>&1 & }

      # Line-editing keys (kitty sends these; zsh has no default bindings)
      bindkey '^[[H'    beginning-of-line   # Home
      bindkey '^[[F'    end-of-line         # End
      bindkey '^[OH'    beginning-of-line   # Home (application mode)
      bindkey '^[OF'    end-of-line         # End (application mode)
      bindkey '^[[3~'   delete-char         # Delete
      bindkey '^[[1;3D' backward-word       # Option-Left
      bindkey '^[[1;3C' forward-word        # Option-Right
      bindkey '^[b'     backward-word
      bindkey '^[f'     forward-word

      source ~/.zsh_hm
    '';
  };

  # kitty itself is installed outside Nix (/usr/local/bin/kitty); only manage its config.
  programs.kitty = {
    enable = true;
    package = null;
    font = {
      name = "TerminessTTF Nerd Font Mono";
      size = 18;
    };
    settings = {
      macos_option_as_alt = "yes";
    };
    keybindings = {
      # Cmd-Left/Right act as Home/End (Ctrl-A / Ctrl-E)
      "cmd+left" = "send_text all \\x01";
      "cmd+right" = "send_text all \\x05";
    };
  };

  # `nix develop` always execs bash for its interactive shell (it reads $SHELL
  # from the dev-shell environment, which nixpkgs' stdenv setup points at its
  # own bash), regardless of the user's login shell. Without this, that shell
  # has no aliases, prompt, or direnv/starship integration. initExtra is used
  # throughout (rather than profileExtra) because that bash is a non-login
  # shell, so ~/.bash_profile is never sourced.
  programs.bash = {
    enable = true;
    enableCompletion = true;

    initExtra = ''
      # Ensure auto-wrap (margin mode) is enabled
      tput smam 2>/dev/null || true

      [ -f "$HOME/.cargo/env" ] && . "$HOME/.cargo/env"
      if JAVA_HOME=$(/usr/libexec/java_home 2>/dev/null); then
        export JAVA_HOME
        export PATH="$JAVA_HOME/bin:$PATH"
      fi

      # Carried over from the old ~/etc/profile.sh
      export PATH="/usr/local/opt/coreutils/libexec/gnubin:$HOME/.rubies/ruby-3.1.1/bin:$PATH:/usr/local/sbin:$HOME/etc/scripts:$HOME/go/bin"

      e() { nohup "${pkgs.emacs}/Applications/Emacs.app/Contents/MacOS/Emacs" "$@" >/dev/null 2>&1 & }

      source ~/.zsh_hm
    '';
  };

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  programs.starship.enable = true;

  # Home Manager is pretty good at managing dotfiles. The primary way to manage
  # plain files is through 'home.file'.
  home.file = {
    # # Building this configuration will create a copy of 'dotfiles/screenrc' in
    # # the Nix store. Activating the configuration will then make '~/.screenrc' a
    # # symlink to the Nix store copy.
    # ".screenrc".source = dotfiles/screenrc;

    # # You can also set the file content immediately.
    # ".gradle/gradle.properties".text = ''
    #   org.gradle.console=verbose
    #   org.gradle.daemon.idletimeout=3600000
    # '';
    ".gitignore_global".source = ./config/git/gitignore_global;
    ".zsh_aliases".text = ''
      # Directory listing
      # alias ls='eza --color=auto'
      # alias ll='eza -lF'
      # alias la='eza -laF'
      # alias lt='eza -lT'

      # grep colors
      alias grep='grep --color=auto'
      alias egrep='egrep --color=auto'
      alias fgrep='fgrep --color=auto'

      # Home Manager
      alias hm='home-manager'
      alias hms='home-manager switch'

      # Git shortcuts (supplementing git aliases)
      alias gst='git status'
      alias gco='git checkout'
      alias gci='git commit'
      alias lg='lazygit'
    '';
    # Starship config lives in the repo now; programs.starship only writes it when settings is set
    ".config/starship.toml".source = ./config/starship.toml;
    ".zsh_git_tools".source = ./shell/git-tools.sh;
    ".zsh_hm".text = ''
      source ~/.zsh_aliases
      source ~/.zsh_git_tools
    '';
    # ".config/zed/settings.json".source = ./config/zed/settings.json;
    ".config/nixpkgs/config.nix".source = ./config/nixpkgs/config.nix;
    # ".vimrc".source = ./config/vimrc;
  };

  # Home Manager can also manage your environment variables through
  # 'home.sessionVariables'. These will be explicitly sourced when using a
  # shell provided by Home Manager. If you don't want to manage your shell
  # through Home Manager then you have to manually source 'hm-session-vars.sh'
  # located at either
  #
  #  ~/.nix-profile/etc/profile.d/hm-session-vars.sh
  #
  # or
  #
  #  ~/.local/state/nix/profiles/profile/etc/profile.d/hm-session-vars.sh
  #
  # or
  #
  #  /etc/profiles/per-user/dliebgold/etc/profile.d/hm-session-vars.sh
  #
  home.sessionVariables = {
    EDITOR = "hx";
  };

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;

  programs.git = {
    enable = true;

    settings = {
      user = {
        name = "Dan Liebgold";
        email = "dan.liebgold@gmail.com";
      };
      aliases = {
        st = "status";
        co = "checkout";
        ci = "commit";
        br = "branch";
        df = "diff";
        lg = "log --color --graph --pretty=format:'%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%cr) %C(bold blue)<%an>%Creset' --abbrev-commit --";
      };
      core = {
        whitespace = "trailing-space,space-before-tab";
        excludesfile = "${config.home.homeDirectory}/.gitignore_global";
      };
      init.defaultBranch = "main";
      filter = {
        lfs = {
          clean = "git-lfs clean -- %f";
          smudge = "git-lfs smudge -- %f";
          process = "git-lfs filter-process";
          required = true;
        };
      };
      diff.tool = "meld";
      merge.tool = "meld";
      url = {
        "ssh://git@host" = {
          insteadOf = "otherhost";
        };
      };
    };
  };
}
