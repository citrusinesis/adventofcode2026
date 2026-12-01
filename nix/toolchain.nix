{ ... }:
{
  perSystem =
    { inputs', ... }:
    {
      _module.args.rustToolchain = inputs'.fenix.packages.stable.withComponents [
        "cargo"
        "clippy"
        "rust-src"
        "rustc"
        "rustfmt"
        "rust-analyzer"
      ];
    };
}
