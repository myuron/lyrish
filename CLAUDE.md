# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## 概要

lyrishは、関数型のシステムプログラミング言語[Lyren](https://github.com/lyren-lang/lyren)で書くシェル。POSIX sh互換を目指す。現在は、クォート、行の継続、コメント、`;`、`&&`、`||`でつないだリストを解釈してコマンドを実行するだけで、展開、変数の代入、パイプ、リダイレクト、`cd`は未実装。

## コマンド

`lyr`はflakeの開発シェルが提供する。`nix develop`に入って実行するか、`nix develop -c lyr ...`とする。

```sh
lyr task check                # lint・ビルド・テスト(コミット前に実行)
lyr check                     # 実行せずに型などを検査
lyr run                       # devプロファイルでビルドして実行
lyr build --profile release   # .work/release/app/main に出力(devは .work/dev/app/main)
lyr build && lyr test         # 宣言済みのテストをすべて実行
lyr test tests/syntax.lyr     # 1ファイルだけ実行
lyr fmt --write               # Lyrenコードを整形
nix fmt                       # Nixファイルを整形
```

`LYREN_TEST_CASE`によるケース単位の絞り込みはS0方言専用で、full方言のこのプロジェクトでは使えない。

CI(`.github/workflows/ci.yml`)は`lyr task check`に加えて、flakeの評価、`nix fmt -- --ci`、`lyr fmt --check`を実行する。

## 構成

- ルートの`.config.lyr`がワークスペース定義で、メンバー、プロファイル、タスク、方言(`full`)を宣言する。各パッケージのターゲットは`app/.config.lyr`のような個別の`.config.lyr`に書く。
- `app`パッケージのバイナリ`//app:main`は`app/main.lyr`から作られる。`shell.lyr`(読み取りと実行のループ)が`syntax.lyr`(構文解析)と`action.lyr`(`exit`かプログラムかの判定)を順に呼び、この2つはOSに触れない。リストは構文解析がすべて済んでから実行するので、構文エラーのあるリストは途中のコマンドも実行しない。各コマンドは前にある演算子を持ち、`shell.lyr`が直前のステータスと合わせて実行するか飛ばすかを決める。単語は、どこがクォートされていたかを残すため部品の列で持ち、`action.lyr`で文字列にする。`terminal.lyr`は標準入力が端末かどうかを`/proc`で判定するので、プロンプトはLinuxでしか出ない。
- `tests/shell.lyr`は、ビルド済みの`.work/dev/app/main`を起動して全体の動作を確かめる。`lyr test`は先にビルドしないので、単独では`lyr task test_shell`を使う。
- 標準入力は1バイトずつ読む。起動したプログラムが同じ入力の続きを読むため、先読みしてはいけない。
- importのパスは、同じパッケージ内なら`env.package.<module>`、`tests/`からappのモジュールを使うなら`env.deps.app.<module>`、標準ライブラリなら`env.std`と`env.core`。

実装はTDDで進め、失敗するテストを先に書く。

**テストを追加したら、ルートの`.config.lyr`の`steps`にも`test`タスクを追加する。** タスク名にハイフンは使えない。`tests/`に置いただけのファイルは、`lyr test`でも`lyr task check`でも警告なしに無視される。

## Lyrenの調べ方

Lyrenはpre-alphaで変化が速い。構文やAPIは推測せず、`flake.lock`で固定したバージョンのソースで確認する。

```sh
nix flake archive --json | jq -r '.inputs.lyren.path'   # ソースのパス
```

このパスの下で、特に次を参照する。

- `lyren/.x/spec/`: 言語仕様
- `lyren/std/next/`: full方言の標準ライブラリとドキュメント(`host.md`は引数・入出力・環境変数、`testing.md`はテスト)
- `lyren/compiler/examples/next/`: full方言のサンプル

## Lyrenのバグ

Lyrenは開発中で未成熟なため、バグが発生する可能性が高い。バグを踏んだ場合は、黙って回避せずユーザーに報告する。

## Lyrenの更新

`flake.nix`の`lyren.url`にあるコミットIDを書き換え、`nix flake lock`を実行する。LyrenのリポジトリはSHA-256形式のGitなので、`github:`ではなくコミットのtarball URLで固定している。nixpkgsはLyren側の固定に追従する。

## コミット

コミットメッセージはConventional Commitsに従い、英語で書く。
