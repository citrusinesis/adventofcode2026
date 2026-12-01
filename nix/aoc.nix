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
      packages = {
        aoc = pkgs.writeShellApplication {
          name = "aoc";

          runtimeInputs = [
            pkgs.coreutils
            pkgs.curl
            pkgs.gnugrep
            pkgs.gnused
            pkgs.git
            rustToolchain
          ];

          runtimeEnv = {
            AOC_YEAR = "2026";
            AOC_TEMPLATE_FILE = "${./templates/day.rs}";
          };

          text = builtins.readFile ./scripts/aoc.sh;
        };

        default = self'.packages.aoc;
      };

      apps = {
        aoc = {
          type = "app";
          program = "${self'.packages.aoc}/bin/aoc";
        };

        default = self'.apps.aoc;
      };
    };
}
