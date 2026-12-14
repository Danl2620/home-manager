# Linux-only settings.
{...}: {
  programs.emacs.enable = true;

  # The terminal here is Sekka's Hotaru, which launches fish via
  # /etc/xdg/aizome/hotaru-shell, so kitty isn't installed; only its config is kept.
  programs.kitty.package = null;

  programs.zsh.initContent = ''
    e() { nohup emacs "$@" >/dev/null 2>&1 & }
  '';
  programs.bash.initExtra = ''
    e() { nohup emacs "$@" >/dev/null 2>&1 & }
  '';
  programs.fish.functions.e = ''
    nohup emacs $argv >/dev/null 2>&1 &
  '';
}
