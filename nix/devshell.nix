{ ... }:
{
  perSystem =
    {
      pkgs,
      rustToolchain,
      self',
      ...
    }:
    {
      devShells.default = pkgs.mkShell {
        packages = [
          rustToolchain
          self'.packages.aoc
        ];

        RUST_SRC_PATH = "${rustToolchain}/lib/rustlib/src/rust/library";
      };
    };
}
