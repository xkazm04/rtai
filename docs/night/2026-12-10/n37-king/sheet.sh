#!/usr/bin/env bash
# n37 king: a contact sheet of movie frames, cropped round the screen centre (the camera is on him).
#   sheet.sh <take.mp4> <from tick> <to tick> <step> <out.png> [crop=300] [cols=10] [dy=-40]
# A hit-stop holds a tick over several frames, so ticks are mapped to movie frames through the probe's `frame`.
mp4="$1"; from="$2"; to="$3"; step="$4"; out="$5"; crop="${6:-300}"; cols="${7:-10}"; dy="${8:--40}"
sel=$(node -e "
const r=JSON.parse(require('fs').readFileSync(process.argv[1],'utf8')).rows;const [a,b,s]=process.argv.slice(2).map(Number);
const by=new Map(r.map(x=>[x.tick,x.frame]));const out=[];for(let t=a;t<=b;t+=s)if(by.has(t))out.push('eq(n\\\\,'+(by.get(t)-1)+')');
console.log(out.length+' '+out.join('+'))" "$(dirname "$mp4")/probe.json" "$from" "$to" "$step")
n=${sel%% *}; expr=${sel#* }; rows=$(( (n + cols - 1) / cols ))
/c/ffmpeg/bin/ffmpeg -y -loglevel error -i "$mp4" -vf "select='$expr',crop=$crop:$crop:(iw-$crop)/2:(ih-$crop)/2+($dy),tile=${cols}x${rows}:padding=2:color=white" -vsync 0 -frames:v 1 "$out"
echo "sheet $out: ticks $from-$to step $step ($n frames)"
