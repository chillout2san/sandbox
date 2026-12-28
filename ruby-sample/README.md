# ruby-sample

Ruby の基本文法と Rails（API 用途）を学ぶためのディレクトリ。題材は Todo アプリの API。

## Rails アプリの動かし方

Rails 8.1 と MySQL 8.4 を Docker で動かす。Mac 側に Rails を入れる必要はない。

```bash
docker compose run --rm api bash -c "bundle install && bin/rails db:prepare"   # 初回のみ
docker compose up                                                              # http://localhost:3000
```

起動中に Rails のコマンドを使う時は、コンテナに入る。

```bash
docker compose exec api bash
bin/rails console      # 対話環境
bin/rails db:migrate   # マイグレーションの実行
```

- gem と MySQL のデータは、それぞれ Docker の volume（`bundle` / `db`）に入る。`docker compose down` では消えず、`docker compose down -v` で消える
- `todos` の主キーは UUID。MySQL には UUID 型がないので `varchar(36)` にしている

## Ruby のバージョン管理

Rails アプリはコンテナの Ruby で動くので、ここは Mac 側で Ruby のコードを試す時の話。

[mise](https://mise.jdx.dev/) で、このディレクトリの中だけ Ruby 4.0.10 を使う。

```bash
cd ruby-sample
mise trust     # 初回のみ
mise install   # Ruby 4.0.10 を入れる
ruby -v        # => ruby 4.0.10 ...
```

- Ruby 本体は mise のディレクトリ（`~/.local/share/mise/installs/ruby/4.0.10/`）に入る。`mise.toml` は「このディレクトリでどの版を使うか」を指定しているだけ
- ディレクトリの外では、グローバル設定かシステムの Ruby に戻る
- `mise.toml` の `[env]` で `BUNDLE_PATH=vendor/bundle` を設定しているので、`bundle install` した gem は Gemfile と同じ階層の `vendor/bundle/` に入る（npm の `node_modules` 相当）

### mise のバージョンについて

mise 2026.12.2 より前の版で、native-tls でビルドされたもの（Homebrew 版や Nix 版など）は、macOS で `mise install` が失敗する。署名検証のために接続する `tuf-repo-cdn.sigstore.dev` が TLS 1.3 必須になったのに、Secure Transport は TLS 1.2 までしか使えないため（[jdx/mise#16409](https://github.com/jdx/mise/issues/16409)）。mise を 2026.12.2 以降に上げれば直る。

## 今後

- `Todo` の保存時に UUID v7 を `id` に入れる処理を足す（今はまだなく、`id` を指定しないと保存できない）
- Todo の API（ルーティング、コントローラー、バリデーション、テスト）を作る
