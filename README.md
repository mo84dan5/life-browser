# Life Browser

マークダウンで記事を書けるブログアプリケーションです。

## 技術スタック

- Ruby 3.4.8 / Rails 8.1.2
- SQLite3
- Tailwind CSS
- Hotwire (Turbo + Stimulus)
- Propshaft (アセットパイプライン)
- Docker / Docker Compose

## 主な機能

- マークダウン記事の作成・編集・公開管理(下書き/公開)
- コードブロックのシンタックスハイライト (Rouge)
- タグによる記事分類・フィルタリング
- 記事内への画像アップロード・埋め込み
- 全文検索
- リアルタイムマークダウンプレビュー
- ダークモード対応
- スラッグベースのURL (`/articles/:slug`)
- 管理者認証 (bcrypt)

## セットアップ

### Docker Compose (推奨)

```bash
docker compose up
```

http://localhost:3000 でアクセスできます。

### ローカル環境

```bash
# 依存関係のインストール
bundle install

# データベースのセットアップ
bin/rails db:prepare

# Tailwind CSSのビルド
bin/rails tailwindcss:build

# サーバー起動
bin/rails server
```

### 管理者の作成

Railsコンソールで管理者ユーザーを作成してください。

```bash
bin/rails console
```

```ruby
AdminUser.create!(password: "your_password")
```

`/login` から管理画面にログインできます。

## ディレクトリ構成

```
app/
  controllers/
    admin/          # 管理者用コントローラー (記事CRUD, 画像アップロード, プレビュー)
    articles_controller.rb   # 公開記事の一覧・詳細
    tags_controller.rb       # タグの一覧・詳細
    sessions_controller.rb   # ログイン/ログアウト
  models/
    article.rb      # 記事モデル (title, body, slug, status)
    tag.rb           # タグモデル
    article_tag.rb   # 記事-タグの中間テーブル
    admin_user.rb    # 管理者モデル
  services/
    markdown_renderer.rb  # マークダウン→HTML変換
    rouge_renderer.rb     # シンタックスハイライト
    image_uploader.rb     # 画像アップロード処理
  views/
    articles/        # 記事一覧・詳細ビュー
    tags/            # タグ一覧・詳細ビュー
    admin/           # 管理画面ビュー
    shared/          # ヘッダー, フッター等の共通パーシャル
```

## ライセンス

MIT
