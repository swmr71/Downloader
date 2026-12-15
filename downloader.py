import yt_dlp
import csv
import os
import shutil

# --- 設定エリア ---
CSV_FILE = 'videos.csv'
# ------------------

def find_ffmpeg():
    """システムの ffmpeg を優先し、無ければ imageio-ffmpeg (Windows等) を使う。"""
    path = shutil.which('ffmpeg')
    if path:
        return path
    try:
        import imageio_ffmpeg
        return imageio_ffmpeg.get_ffmpeg_exe()
    except ImportError:
        return ''

FFMPEG_PATH = find_ffmpeg()

def download_video(url):
    ydl_opts = {
            # 映像と音声をそれぞれmp4/m4aで取得
            'format': 'bestvideo[ext=mp4]+bestaudio[ext=m4a]/best[ext=mp4]/best',
            'outtmpl': 'downloads/%(title)s.%(ext)s',
            'ignoreerrors': True,
            'merge_output_format': 'mp4',
            'ffmpeg_location': FFMPEG_PATH,
            'overwrites': True,

            # --- ここが重要！再生互換性を高める魔法の設定 ---
            #'postprocessors': [{
            #    'key': 'FFmpegVideoConvertor',
            #    'preferedformat': 'mp4',  # mp4に変換
            #}],
            # 映像をH.264(libx264)という超標準形式にするための追加引数
            #'postprocessor_args': [
            #    '-vcodec', 'libx264',
            #    '-acodec', 'aac'
            #],
            # ----------------------------------------------
            'verbose': True,
        }
    
    try:
        with yt_dlp.YoutubeDL(ydl_opts) as ydl:
            print(f"\n--- ダウンロード開始: {url} ---")
            ydl.download([url])
        return True
    except Exception as e:
        print(f"エラー発生: {e}")
        return False

def process_list():
    rows = []
    if not os.path.exists(CSV_FILE):
        print(f"エラー: {CSV_FILE} が見つかりません。")
        return

    # CSV読み込み
    with open(CSV_FILE, 'r', encoding='utf-8') as f:
        reader = csv.reader(f)
        rows = list(reader)

    # 1行ずつ処理
    for row in rows:
        # True または False と書いてあればスキップ
        if len(row) >= 2 and row[1].lower() in ['true', 'false']:
            print(f"スキップ: {row[0]}")
            continue
        
        url = row[0]
        if not url: continue

        # ダウンロード実行
        success = download_video(url)
        
        if success:
            if len(row) < 2:
                row.append('True')
            else:
                row[1] = 'True'
            
            # 1件ごとに保存
            with open(CSV_FILE, 'w', encoding='utf-8', newline='') as f:
                writer = csv.writer(f)
                writer.writerows(rows)
            print(f"完了を記録しました。")

if __name__ == "__main__":
    # ffmpegの存在チェック
    if not FFMPEG_PATH or not os.path.exists(FFMPEG_PATH):
        print("="*50)
        print("致命的エラー: ffmpeg が見つかりません！")
        print("Ubuntu: sudo apt install ffmpeg / Windows: pip install imageio-ffmpeg")
        print("="*50)
    else:
        process_list()