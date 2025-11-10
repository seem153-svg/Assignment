#!/bin/bash
# run.sh - 컨테이너에서 실행: 첫번째 인수로 이미지 URL을 받음
set -e

if [ -z "$1" ]; then
  echo "Usage: run-yolo <image_url>"
  exit 1
fi

IMGURL="$1"
IMGFILE="/data/input.jpg"
WEIGHT="/opt/darknet/yolov3.weights"
CFG="/opt/darknet/cfg/yolov3.cfg"
DATA="/opt/darknet/cfg/coco.data"
DARKNET="/opt/darknet/darknet"

# 필요하면 weights 다운로드 (파일이 없을 때만)
if [ ! -f "$WEIGHT" ]; then
  echo "yolov3.weights not found. Downloading..."
  wget -O "$WEIGHT" https://pjreddie.com/media/files/yolov3.weights
fi

# 이미지 받아오기
echo "Downloading image..."
wget -q -O "$IMGFILE" "$IMGURL"

# 실행: detector test (stdout에 결과 출력)
echo "Running detection..."
cd /opt/darknet
# detector test 은 결과 이미지를 predictions.jpg로 남김
./darknet detector test "$DATA" "$CFG" "$WEIGHT" "$IMGFILE" -dont_show

# 결과 파일(예: predictions.jpg)을 /data로 복사 (선택)
if [ -f predictions.jpg ]; then
  mv -f predictions.jpg /data/predictions.jpg
  echo "Prediction image saved to /data/predictions.jpg"
fi

echo "Done."
