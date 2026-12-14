# macOS-only settings.
{pkgs, ...}: let
  # Shared by zsh and bash. Carried over from the old ~/.zshenv and ~/etc/profile.sh.
  shellInit = ''
    if JAVA_HOME=$(/usr/libexec/java_home 2>/dev/null); then
      export JAVA_HOME
      export PATH="$JAVA_HOME/bin:$PATH"
    fi

    export PATH="/usr/local/opt/coreutils/libexec/gnubin:$HOME/.rubies/ruby-3.1.1/bin:$PATH:/usr/local/sbin"

    e() { nohup "${pkgs.emacs}/Applications/Emacs.app/Contents/MacOS/Emacs" "$@" >/dev/null 2>&1 & }
  '';
in {
  programs.zsh.initContent = shellInit;
  programs.bash.initExtra = shellInit;

  # kitty itself is installed outside Nix (/usr/local/bin/kitty); only manage its config.
  programs.kitty = {
    package = null;
    settings = {
      macos_option_as_alt = "yes";
    };
    keybindings = {
      # Cmd-Left/Right act as Home/End (Ctrl-A / Ctrl-E)
      "cmd+left" = "send_text all \\x01";
      "cmd+right" = "send_text all \\x05";
    };
  };
}
