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

  # home.username and home.homeDirectory are set per machine in flake.nix;
  # platform-specific settings live in darwin.nix and linux.nix.
  home.stateVersion = "25.11"; # Please read the comment before changing.
  home.packages = with pkgs; [
    # (pkgs.nerdfonts.override { fonts = [ "FantasqueSansMono" ]; })
    # (pkgs.writeShellScriptBin "my-hello" ''
    #   echo "Hello, ${config.home.username}!"
    # '')
    git
    git-lfs
    curl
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

  home.sessionPath = [
    "$HOME/etc/scripts"
    "$HOME/go/bin"
  ];

  # Shared across zsh, bash and fish so `nix develop` (which always launches
  # bash, since nixpkgs' stdenv setup sets SHELL=bash) sees the same aliases.
  home.shellAliases = {
    ls = "eza --color=auto";
    ll = "ls -lF";

    # grep colors
    grep = "grep --color=auto";
    egrep = "egrep --color=auto";
    fgrep = "fgrep --color=auto";

    # Home Manager
    hm = "home-manager";
    hms = "home-manager switch";

    # Git shortcuts (supplementing git aliases)
    gst = "git status";
    gco = "git checkout";
    gci = "git commit";
    lg = "lazygit";
  };

  # Login shell is still bash; kitty launches fish while trying it out.
  programs.fish = {
    enable = true;
    interactiveShellInit = ''
      test -f "$HOME/.cargo/env.fish"; and source "$HOME/.cargo/env.fish"
    '';
    # Fish port of shell/git-tools.sh
    functions.git-meld3 = ''
      set -l target master
      set -q argv[1]; and set target $argv[1]
      set -l current HEAD
      set -q argv[2]; and set current $argv[2]
      set -l base (git merge-base $target $current)
      set -l temp (mktemp -d)

      mkdir -p $temp/target $temp/current $temp/base

      git archive $base | tar -x -C $temp/base
      git archive $target | tar -x -C $temp/target
      git archive $current | tar -x -C $temp/current

      meld $temp/target $temp/base $temp/current
      rm -rf $temp
    '';
  };

  programs.zsh = {
    enable = true;
    enableCompletion = true;

    envExtra = ''
      [ -f "$HOME/.cargo/env" ] && . "$HOME/.cargo/env"
    '';

    initContent = ''
      # Ensure auto-wrap (margin mode) is enabled
      tput smam 2>/dev/null || true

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

  programs.kitty = {
    enable = true;
    font = {
      name = "TerminessTTF Nerd Font Mono";
      size = 18;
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
    # Starship config lives in the repo now; programs.starship only writes it when settings is set
    ".config/starship.toml".source = ./config/starship.toml;
    ".zsh_git_tools".source = ./shell/git-tools.sh;
    ".zsh_hm".text = ''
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
        email = "dan.ml.901@gmail.com";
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
    };
  };
}
