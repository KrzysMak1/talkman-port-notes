#!/usr/bin/env bash
# analyze.sh JPG... : metrics for the 13.12 calendar scene (rear). Coords in auto-oriented 3744x4992.
reg(){ magick "$1" -auto-orient -crop "$2" +repage "${@:3}"; }
for J in "$@"; do
 n=$(basename "$J" .jpg)
 # white paper: mean RGB of pixels brighter than 75% gray in the October box
 wr=$(magick "$J" -auto-orient -crop 1400x750+700+2250 +repage \( +clone -colorspace gray -threshold 72% \) -alpha off -compose copy_opacity -composite -background none -format '%[fx:int(mean.r*255/mean.a*mean.a/mean.a)]' info: 2>/dev/null)
 w=$(magick "$J" -auto-orient -crop 1400x750+700+2250 +repage \( +clone -colorspace gray -threshold 72% \) -compose multiply -composite -resize 1x1! -format '%[fx:r] %[fx:g] %[fx:b]' info:)
 m=$(magick "$J" -auto-orient -crop 1400x750+700+2250 +repage -colorspace gray -threshold 72% -format '%[fx:mean]' info:)
 white=$(awk -v m="$m" -v w="$w" 'BEGIN{split(w,a," "); printf "%d/%d/%d", a[1]/m*255, a[2]/m*255, a[3]/m*255}')
 bal=$(awk -v w="$white" 'BEGIN{split(w,a,"/"); printf "R/G=%.3f B/G=%.3f", a[1]/a[2], a[3]/a[2]}')
 wall=$(reg "$J" 800x400+2800+400 -format '%[fx:int(mean.r*255)]/%[fx:int(mean.g*255)]/%[fx:int(mean.b*255)]' info:)
 noise=$(reg "$J" 400x300+3000+450 -colorspace gray -format '%[fx:standard_deviation*255]' info: | cut -c1-5)
 sharp=$(reg "$J" 600x500+1200+2400 -colorspace gray -resize 50% -define convolve:scale='!' -morphology Convolve Laplacian:0 -format '%[fx:standard_deviation*100]' info: | cut -c1-5)
 corner=$(reg "$J" 400x600+80+4000 -colorspace gray -format '%[fx:mean]' info:); centre=$(reg "$J" 800x800+2800+2400 -colorspace gray -format '%[fx:mean]' info:)
 vig=$(awk -v a=$corner -v b=$centre 'BEGIN{printf "%.2f", a/b}')
 exp=$(identify -format '%[EXIF:ExposureTime] ISO%[EXIF:PhotographicSensitivity]' "$J")
 printf "%-16s %-14s white=%-11s %s wall=%-11s noise=%-5s sharp=%-5s vign(corner/centre)=%s\n" "$n" "$exp" "$white" "$bal" "$wall" "$noise" "$sharp" "$vig"
done
