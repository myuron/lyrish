{
  description = "lyrish - a shell written in Lyren";

  inputs = {
    # LyrenのリポジトリはSHA-256のGitオブジェクトを使うため、github:ではなくコミットのtarballで固定する。
    # 更新するときはコミットIDを書き換えて `nix flake lock` を実行する。
    lyren.url = "tarball+https://github.com/lyren-lang/lyren/archive/0bdf8bce52d21afafbae4c13f219ac3c6111cde3e440a69c6bb87c9e85373e83.tar.gz";
    nixpkgs.follows = "lyren/nixpkgs";
  };

  outputs =
    { nixpkgs, lyren, ... }:
    let
      # Lyrenが対応しているプラットフォームのみ
      eachSystem = nixpkgs.lib.genAttrs [
        "aarch64-darwin"
        "x86_64-linux"
      ];
      pkgsFor = system: nixpkgs.legacyPackages.${system};
    in
    {
      devShells = eachSystem (system: {
        default = (pkgsFor system).mkShellNoCC {
          packages = [
            lyren.packages.${system}.lyren
            # tests/shell.lyrが疑似端末を作るscriptコマンド
            (pkgsFor system).util-linux
          ];
        };
      });

      formatter = eachSystem (system: (pkgsFor system).nixfmt-tree);
    };
}
