{ inputs, ... }:
rec {
  system = "x86_64-linux";
  modules = [
  ];
  specialArgs.pkgs-pie = import inputs.nixpkgs-pie.inputs.nixpkgs { inherit system; };
}
