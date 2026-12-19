{ nixpkgs, rust-overlay }:
final: prev:
let
  fetchCargoVendor = import "${nixpkgs.outPath}/pkgs/build-support/rust/fetch-cargo-vendor.nix" {
    inherit (final) lib stdenvNoCC runCommand writers python3 cargo gitMinimal cacert;
    nix-prefetch-git = final.nix-prefetch-git.override { git-lfs = null; };
  };
in
{
  subtunnel = final.callPackage ../packages/subtunnel { };
  zizmor = final.callPackage ../packages/zizmor/default.nix {
    inherit fetchCargoVendor;
    inherit (final) rust-bin makeRustPlatform;
  };
}
