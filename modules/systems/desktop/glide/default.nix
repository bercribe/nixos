{
  pkgs,
  lib,
  local,
  ...
}: {
  programs.glide-browser = import ../firefox-base.nix {inherit pkgs lib local;};
  xdg.configFile."glide/glide.ts".source = ./glide.ts;
}
