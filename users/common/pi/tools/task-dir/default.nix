{ config, pkgs, ... }:
{
  home.packages = [ (pkgs.callPackage ./package.nix { inherit (config.home) homeDirectory; }) ];
}
