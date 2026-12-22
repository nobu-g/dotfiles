---
name: debug-actions-test-linux
description: この dotfiles リポジトリの test-linux CI(Linuxbrew を非標準 HOMEBREW_PREFIX に入れ、全部ソースビルドする Docker ベースのジョブ)が失敗・ハング・タイムアウトしたときのデバッグ手順。最小再現の作り方、ログの読み方、既知の故障と対処(Homebrew の env/フラグ)をまとめる。「test-linux を直して」「brew の CI が落ちる」などの依頼で使う。
---

# test-linux CI のデバッグ

`.github/workflows/test-linux.yml` は各ディストリの Docker で `make init deploy`(インストールの実体は `init/homebrew/main.sh`)と `make test` を実行する。ほぼ全 formula がソースビルドなので、上流の障害、ビルド依存、`post_install`、並列実行の競合、時間超過のどれでも落ちる。下の「既知の故障」に無い原因も普通に起きる。

## 前提

- 非標準 prefix(`/home/user/.linuxbrew`)は意図的で、標準の prefix に変えるのは解ではない。
- ローカル Docker のビルド結果を CI の証拠にしない。arm64 では SIGILL(終了コード 132)などの偽陽性が出る。実 amd64 で再現する。`post_install` のロジックの故障だけは `--platform linux/amd64` + Rosetta でも再現できる。
- `init/homebrew/main.sh` は `set -e` ではないので、失敗した `brew` はそこで止まらず、`make test` で「ツールが無い」形で現れる。先に install ログの `has failed!` / `Error:` を見る。
- ブランチの作成・切り替え、commit、push は、ユーザーが依頼したときだけ行う。

## 手順

1. 最初に失敗した formula を特定する。以降の失敗は連鎖が多い。

   ```sh
   gh run list --workflow test-linux.yml --limit 5
   gh run view --job <id> --log | grep -nE "has failed|Error:|already locked|returned error|unable to|SIGILL|Killed|post-install|Result: FAIL|not ok "
   ```

2. 最小再現を作る。`templates/repro-openssl.yml` を `.github/workflows/` に、`templates/bundle-race.sh` を `.github/repro/` に置き、`test-workflow` ブランチで回す(~10 分。フルは数時間)。仮説は `MODE` で切り替え、新しい症状には MODE を足す。
3. 原因を一次情報で確かめ、最小の対処を選び、最小再現で効果を確認する。
4. `init/homebrew/main.sh`、`dockerfile/*`、`Brewfile` に反映し、再現用のファイルを削除する。main への push か pull request でフルの test-linux が走る。

## 一次情報

- ビルド失敗: `~/.cache/Homebrew/Logs/<formula>/*.log` の末尾、`brew install --verbose <formula>`。
- `post_install` 失敗: `HOMEBREW_DEVELOPER=1 brew postinstall <formula>`。通常は握りつぶされるエラーが出る。ただし `forbid_packages_from_paths` も無効になり、挙動が変わり得る。
- TLS や env の効き: `brew config`。依存: `brew deps --tree <f>`。
- 社内ネットワークでは Zscaler が ghcr.io を TLS 傍受する。ローカルで再現するときは、`security find-certificate -a -p -c "Zscaler" /Library/Keychains/System.keychain` の証明書をコンテナの `/usr/local/share/ca-certificates/` に置き、`update-ca-certificates` を実行する。

## 既知の故障

`init/homebrew/main.sh` の現在の対策は、`HOMEBREW_NO_INSTALL_FROM_API=1`、`HOMEBREW_CURL_PATH`、bundle の1回リトライの3つ(2026-08-06 に全4 dist 緑で確認した最小構成)。

- **JSON-API 経路**: API 経由のインストールでは、`postinstall` 子プロセスの formula 解決が失敗する(`No available formula with the name "packages.<arch>.jws.json"`)。`post_install` を持つ全 formula が失敗扱いになり、openssl@3 の cert.pem も張られず、brewed git/curl の TLS が全滅する(`unable to get local issuer certificate`)。`.rb.incomplete` の自己ロックや `source code not found at .../api-source/...` も同じ原因。→ `HOMEBREW_NO_INSTALL_FROM_API=1`(homebrew/core の clone 約1.4GB が走る)。
- **`SSL_CERT_FILE` / `GIT_SSL_CAINFO` は効かない**: `bin/brew` は `env -i` で環境を作り直し、`HOMEBREW_*` と少数の変数しか通さない。
- **GNU 系ミラーの障害**(404、部分 DL、checksum 不一致): まず再実行で一過性か切り分ける。formula の mirror 定義にはフォールバックしない。恒常的なら `HOMEBREW_CURL_PATH` の `init/homebrew/linux/curl-gnu-mirror.sh` で mirrors.kernel.org に書き換える。ftp.gnu.org も長時間落ちるので書き換え先にしない。ラッパーは絶対パスの `/usr/bin/curl` を exec する(素の `curl` は brew の shim 経由で無限再帰する)。
- **bottle が fetch 完了前に pour される**(Homebrew/brew#15957、`rb_sysopen - ....bottle.tar.gz`): bundle を1回リトライする。
- **散発的な競合の再発**(`has already locked ...incomplete` など): `HOMEBREW_DOWNLOAD_CONCURRENCY=1`、`HOMEBREW_NO_INSTALL_CLEANUP=1`、`HOMEBREW_NO_AUTO_UPDATE=1`、`HOMEBREW_CURL_RETRIES=<n>` を加えて切り分ける。`--jobs` / `HOMEBREW_BUNDLE_JOBS` は無視される。
- **時間超過**(ホストランナーの上限は 6h): 非標準 prefix では bottle が pour されず、node 1本で約2時間かかるのが正常。まずハングを除き、次に重い formula の削減、glibc が新しいベースイメージ(古いと glibc+gcc からビルドする)、`timeout-minutes` を検討する。
- **ビルド依存の不足**: `dockerfile/<dist>.dockerfile` に追加する。
- **どうしても入らない formula**: `Brewfile` から外すか代替にする。判断はユーザーに仰ぐ。
