#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/../.."
mkdir -p build/launch-video dist
for scene in intro setup wake install; do
  swiftc media/video-src/common.swift "media/video-src/scenes/$scene.swift" -o "build/launch-video/render-$scene"
  "build/launch-video/render-$scene"
done
python3 - <<'PY'
import subprocess
from pathlib import Path
scenes=[('intro','说一句，唤醒 Skydive。',3),('setup','设置唤醒词。关闭窗口，后台待命。',4),('wake','说你好 Skydive，打字状态也能开启语音。',5),('install','下载DMG，拖出应用，开始使用。',3)]
for name,words,length in scenes:
    base=Path('build/launch-video')/name
    base.with_suffix('.txt').write_text(words)
    subprocess.run(['say','-v','Tingting','-r','225','-f',str(base.with_suffix('.txt')),'-o',str(base.with_suffix('.aiff'))],check=True)
    duration=float(subprocess.check_output(['ffprobe','-v','error','-show_entries','format=duration','-of','default=noprint_wrappers=1:nokey=1',str(base.with_suffix('.aiff'))]))
    speed=max(1,duration/(length-0.15))
    subprocess.run(['ffmpeg','-hide_banner','-loglevel','error','-y','-i',str(base.with_suffix('.aiff')),'-af',f'atempo={speed:.6f},apad,atrim=duration={length},afade=t=out:st={length-0.08}:d=0.08','-ar','48000','-ac','2',str(base.with_suffix('.wav'))],check=True)
Path('build/launch-video/audio.txt').write_text(''.join(f"file '{name}.wav'\n" for name,_,_ in scenes))
PY
ffmpeg -hide_banner -loglevel error -y -f concat -safe 0 -i build/launch-video/audio.txt -c:a pcm_s16le build/launch-video/narration.wav
ffmpeg -hide_banner -loglevel error -y -filter_complex_threads 1 \
  -loop 1 -framerate 30 -t 3.4 -i build/launch-video/intro.png \
  -loop 1 -framerate 30 -t 4.4 -i build/launch-video/setup.png \
  -loop 1 -framerate 30 -t 5.4 -i build/launch-video/wake.png \
  -loop 1 -framerate 30 -t 3.0 -i build/launch-video/install.png \
  -i build/launch-video/narration.wav \
  -filter_complex "[0:v]zoompan=z='1+0.01*on/102':d=1:s=1920x1080:fps=30,format=yuv420p,settb=AVTB[v0];[1:v]zoompan=z='1+0.01*on/132':d=1:s=1920x1080:fps=30,format=yuv420p,settb=AVTB[v1];[2:v]zoompan=z='1+0.01*on/162':d=1:s=1920x1080:fps=30,format=yuv420p,settb=AVTB[v2];[3:v]format=yuv420p,settb=AVTB[v3];[v0][v1]xfade=transition=fade:duration=0.4:offset=3[a];[a][v2]xfade=transition=fade:duration=0.4:offset=7[b];[b][v3]xfade=transition=fade:duration=0.4:offset=12[v]" \
  -map '[v]' -map 4:a -frames:v 450 -t 15 -c:v libx264 -threads 4 -preset medium -crf 18 -pix_fmt yuv420p -r 30 -c:a aac -b:a 192k -movflags +faststart dist/SkydiveWake-15s-demo.mp4
ffmpeg -hide_banner -loglevel error -y -i dist/SkydiveWake-15s-demo.mp4 -filter_complex "fps=10,scale=960:-1:flags=lanczos,split[a][b];[a]palettegen=stats_mode=diff[p];[b][p]paletteuse=dither=sierra2_4a" -loop 0 media/demo-preview.gif
ffmpeg -hide_banner -loglevel error -y -ss 4 -i dist/SkydiveWake-15s-demo.mp4 -frames:v 1 media/demo-poster.jpg
