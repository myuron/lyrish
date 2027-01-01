# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## 概要

lyrishは、関数型のシステムプログラミング言語[Lyren](https://github.com/lyren-lang/lyren)で書くシェル。現在は`lyr init`の雛形だけで、シェルの機能は未実装。

## コマンド

`lyr`はflakeの開発シェルが提供する。`nix develop`に入って実行するか、`nix develop -c lyr ...`とする。

```sh
lyr task check                # lint・ビルド・テスト(コミット前に実行)
lyr check                     # 実行せずに型などを検査
lyr run                       # devプロファイルでビルドして実行
lyr build --profile release   # .work/release/app/main に出力(devは .work/dev/app/main)
lyr test                      # 宣言済みのテストをすべて実行
lyr test tests/greeting.lyr   # 1ファイルだけ実行
lyr fmt --write               # Lyrenコードを整形
nix fmt                       # Nixファイルを整形
```

`LYREN_TEST_CASE`によるケース単位の絞り込みはS0方言専用で、full方言のこのプロジェクトでは使えない。

CI(`.github/workflows/ci.yml`)は`lyr task check`に加えて、flakeの評価、`nix fmt -- --ci`、`lyr fmt --check`を実行する。

## 構成

- ルートの`.config.lyr`がワークスペース定義で、メンバー、プロファイル、タスク、方言(`full`)を宣言する。各パッケージのターゲットは`app/.config.lyr`のような個別の`.config.lyr`に書く。
- `app`パッケージのバイナリ`//app:main`は`app/main.lyr`から作られる。
- importのパスは、同じパッケージ内なら`env.package.<module>`、`tests/`からappのモジュールを使うなら`env.deps.app.<module>`、標準ライブラリなら`env.std`と`env.core`。

**テストを追加したら、ルートの`.config.lyr`の`steps`にも`test`タスクを追加する。** `tests/`に置いただけのファイルは、`lyr test`でも`lyr task check`でも警告なしに無視される。

## Lyrenの調べ方

Lyrenはpre-alphaで変化が速い。構文やAPIは推測せず、`flake.lock`で固定したバージョンのソースで確認する。

```sh
nix flake archive --json | jq -r '.inputs.lyren.path'   # ソースのパス
```

このパスの下で、特に次を参照する。

- `lyren/.x/spec/`: 言語仕様
- `lyren/std/next/`: full方言の標準ライブラリとドキュメント(`host.md`は引数・入出力・環境変数、`testing.md`はテスト)
- `lyren/compiler/examples/next/`: full方言のサンプル

## Lyrenの更新

`flake.nix`の`lyren.url`にあるコミットIDを書き換え、`nix flake lock`を実行する。LyrenのリポジトリはSHA-256形式のGitなので、`github:`ではなくコミットのtarball URLで固定している。nixpkgsはLyren側の固定に追従する。

## コミット

コミットメッセージはConventional Commitsに従い、英語で書く。
