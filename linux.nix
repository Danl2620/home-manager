# Linux-only settings.
{pkgs, ...}: {
  home.packages = with pkgs; [
    nerd-fonts.terminess-ttf
  ];

  # Lets kitty and other apps find fonts installed through home.packages.
  fonts.fontconfig.enable = true;

  programs.emacs.enable = true;

  # Trying fish without changing the login shell; set to "zsh" to try that instead.
  programs.kitty.settings.shell = "fish";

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
