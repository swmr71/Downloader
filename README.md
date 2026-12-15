# Downloader

`videos.csv` に書いた URL を、yt-dlp で順番にダウンロードするツールです。
完了した行には `True` が記録され、次回以降はスキップされます。

## 使い方

実行したフォルダの `videos.csv` を読み、`downloads/` に保存します。

    URLを1行1件で videos.csv に書く
    downloader

## インストール

### apt (Ubuntu 24.04)

自前 apt リポジトリ (dockapt) から入れます。yt-dlp は同梱、ffmpeg は依存で入ります。

    sudo mkdir -p /etc/apt/keyrings
    curl -fsSL https://apt.clusters-prj.com/key.asc | sudo tee /etc/apt/keyrings/clusters-prj.asc >/dev/null
    printf 'Types: deb\nURIs: https://apt.clusters-prj.com\nSuites: stable\nComponents: main\nSigned-By: /etc/apt/keyrings/clusters-prj.asc\n' | sudo tee /etc/apt/sources.list.d/clusters-prj.sources >/dev/null
    sudo apt update
    sudo apt install downloader

yt-dlp を最新にしたいときは、新しいタグ (`v1.0.1` など) を push してリリースし直し、`sudo apt upgrade` します。

### リリース手順 (メンテナ向け)

`v1.0.0` のようなタグを push すると GitHub Actions が `.deb` をビルドし、dockapt へ登録して Release に添付します。
リポジトリの Secrets に `DOCKAPT_URL` と `DOCKAPT_TOKEN` が必要です。

### ソースから (Windows など)

    pip install -r requirements.txt
    python downloader.py

Windows では imageio-ffmpeg が ffmpeg を用意します。Linux では `apt install ffmpeg` が優先されます。
