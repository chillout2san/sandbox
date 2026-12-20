# ruby-sample

Ruby の基本文法と Rails（API 用途）を学ぶためのディレクトリ。

## Ruby のバージョン管理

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

- Bundler で Rails をこのディレクトリにだけ入れる（`bundle init` → `bundle add rails` → `bundle exec rails new . --api --skip-git --force`）
- Rails で簡単な API アプリを作り、API としての機能を一通り見る
