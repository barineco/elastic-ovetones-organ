# Elastic Overtones Organ

Hammond風ドローバーオルガンシンセサイザー + Elastic Overtones 対応

## Elastic Overtones とは

論文: [Elastic overtones: an equal temperament 12 tone music system with perfect fifths](https://arxiv.org/abs/2601.08074)

オクターブ比を 2.0 から 1.9725786270914... に変更することで、完全5度を正確に実現しながら12平均律との互換性を維持する手法です。

## デモ音源

J.S. Bach: Toccata and Fugue in D minor, BWV 538 "Dorian"

- [Elastic Overtones](docs/demo_bwv538_elastic-overtones.mp3)
- [Traditional](docs/demo_bwv538_traditional.mp3)

## 機能

- ドローバー13本: Hammond互換9本 + 拡張4本
- モード: 標準 / elastic overtones 切り替え
- per-harmonic ステレオ: 各倍音の周波数に基づく空間配置
- オルガンスタイル: Hammond（均一アタック）/ Pipe Organ（周波数依存アタック）
- エフェクト: Filter, Reverb, Tremolo, Vibrato, Leslie, Chorus

## ビルド

### macOS (Qt)

```bash
cd src
export PATH="/opt/homebrew/opt/qt@5/bin:$PATH"
faust2caqt -midi -nvoices 32 -effect auto organ_main.dsp
open organ_main.app
```

### JUCE Plugin

```bash
cd src
faust2juce -midi -nvoices 32 -effect auto -jucemodulesdir /path/to/JUCE/modules organ_main.dsp
```

## ファイル構成

```
src/
├── organ_main.dsp        # メイン
├── harmonic_engine.dsp   # EO計算 加算合成
├── drawbar_system.dsp    # ドローバー
├── stereo_imaging.dsp    # ステレオ配置
└── effects.dsp           # エフェクト
```

## 参考: ドローバー設定

- [Hammond B3 World - Drawbar Settings](https://b3world.com/hammond-drawbar-settings.html)

## 作者

- 猫琴娜 (barineco)
    - Bluesky   https://bsky.app/profile/barine.co
    - GitHub    https://github.com/barineco

- Aine Acoustics (nagiha)
    - YouTube   https://www.youtube.com/@nagiha
    - Website   https://aine.ac

## ライセンス

MIT License - copyright (c) 2025 barine.co / aine.ac
