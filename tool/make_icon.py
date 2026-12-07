#!/usr/bin/env python3
"""アプリアイコンを描く。

送る（紙飛行機）だけを大きく置く。48dp では束や本文の線は潰れて読めないので、
意味は名前（Stow Stack Send）に任せ、形は一目で分かるものにする。
色は lib/presentation/theme.dart の紙面色に合わせる。再生成は:

    python3 tool/make_icon.py

assets/icon/icon.png            … 背景込み（ストア・旧来のランチャー用）
assets/icon/icon_foreground.png … 背景なし（アダプティブアイコンの前景）
"""

from pathlib import Path

from PIL import Image, ImageDraw

SIZE = 1024
SS = 4  # 大きく描いて縮める（アンチエイリアス）

PAPER = (243, 239, 231, 255)  # F3EFE7（ランチャーの背景色と同じ）
ACCENT = (47, 93, 80, 255)  # 2F5D50（theme のアクセント）
ACCENT_DARK = (35, 72, 62, 255)  # 折り目の影

OUT = Path(__file__).resolve().parent.parent / 'assets' / 'icon'


def draw_icon(draw, cx, cy, scale):
    """紙飛行機（ダーツ形）。cx/cy は図の中心、scale = 1.0 で 1024 基準。

    2 面に分けて折り目を見せる。要素は中心から 420px 以内（丸マスクで欠けない）。
    """
    ox, oy = cx, cy

    # 機首は右、尾は左。尾の切れ込みで「紙飛行機」と分かる形にする。
    nose = (ox + 330 * scale, oy - 10 * scale)
    upper = (ox - 240 * scale, oy - 150 * scale)
    notch = (ox - 120 * scale, oy + 6 * scale)
    lower = (ox - 210 * scale, oy + 176 * scale)

    # 上翼（光の当たる側）と下翼（影）。
    draw.polygon([nose, upper, notch], fill=ACCENT)
    draw.polygon([nose, notch, lower], fill=ACCENT_DARK)


def main():
    OUT.mkdir(parents=True, exist_ok=True)

    full = Image.new('RGBA', (SIZE * SS, SIZE * SS), PAPER)
    d = ImageDraw.Draw(full)
    draw_icon(d, SIZE * SS / 2, SIZE * SS / 2 + 8 * SS, SS)
    full.resize((SIZE, SIZE), Image.Resampling.LANCZOS).save(OUT / 'icon.png')

    fg = Image.new('RGBA', (SIZE * SS, SIZE * SS), (0, 0, 0, 0))
    d = ImageDraw.Draw(fg)
    # アダプティブは中央 66% がセーフゾーン。機首が右端で欠けないよう 0.95 倍。
    draw_icon(d, SIZE * SS / 2, SIZE * SS / 2, SS * 0.95)
    fg.resize((SIZE, SIZE), Image.Resampling.LANCZOS).save(
        OUT / 'icon_foreground.png'
    )

    print('wrote', OUT / 'icon.png', OUT / 'icon_foreground.png')


if __name__ == '__main__':
    main()
