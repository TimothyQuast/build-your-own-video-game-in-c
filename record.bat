ffmpeg -f gdigrab -framerate 30 -i title="Jet Game" -t 10 -c:v libx264 -crf 18 -pix_fmt yuv444p capture.mp4
