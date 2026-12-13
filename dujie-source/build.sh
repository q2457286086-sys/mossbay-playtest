#!/bin/bash
set -eu
cd "$(dirname "$0")"
mkdir -p work/win output/play
cat game/*.gd game/balance.json >work/glyphs
pyftsubset /usr/share/fonts/opentype/noto/NotoSerifCJK-Bold.ttc --font-number=2 --text-file=work/glyphs --unicodes=U+0020-007E --output-file=game/Dujie.otf
cd game
godot --headless -s bake.gd
godot --headless --editor --import >../work/import.log 2>&1
godot --headless --export-release Web >../work/web.log 2>&1
godot --headless --export-release Windows >../work/win.log 2>&1
cp *.txt ../output/play/
cp *.txt ../work/win/
touch ../output/play/.nojekyll
sed -i 's/lang="en"/lang="zh-CN"/' ../output/play/index.html
