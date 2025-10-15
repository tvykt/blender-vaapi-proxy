#!/bin/bash

echo
echo "Choose the desired level of scaling for the proxy file(s):"
echo "1) 25%"
echo "2) 50%"
echo "3) 75%"
echo "4) 100%"
read -p "Enter choice [1-4]: " res_scaling

case $res_scaling in
    1) scale_factor=0.25 ; output_file="proxy_25.avi" ;;
    2) scale_factor=0.50 ; output_file="proxy_50.avi" ;;
    3) scale_factor=0.75 ; output_file="proxy_75.avi" ;;
    4) scale_factor=1.00 ; output_file="proxy_100.avi" ;;
    *) echo "Invalid choice. Defaulting to 50%." ; scale_factor=0.50 ; output_file="proxy_50.avi" ;;
esac

echo
echo "Encoding with just I-frames gives smoother scrubbing and guarantees
frame-perfect preview on the timeline - but results in much bigger file sizes."
read -p "Use only I-frames? (Y/n) " inter_only
echo

if [[ "$inter_only" =~ ^[Nn]$ ]]; then
    default_qp=22
else
    default_qp=30
fi

read -p "Set image quality (qp) [0–51, lower is better, default $default_qp]: " qp_val
qp_val=${qp_val:-$default_qp}

if ! [[ "$qp_val" =~ ^[0-9]+$ ]] || [ "$qp_val" -lt 0 ] || [ "$qp_val" -gt 51 ]; then
    echo "Invalid qp value. Defaulting to $default_qp."
    qp_val=$default_qp
fi

mkdir -p BL_proxy

video_files=$(find . -maxdepth 1 -type f \( -iname "*.mkv" -o -iname "*.mov" -o -iname "*.mp4" -o -iname "*.mts" \))

for file in $video_files; do
    filename=$(basename "$file")
    subdirectory="BL_proxy/$filename"
    mkdir -p "$subdirectory"

    resolution=$(ffprobe -v error -select_streams v:0 -show_entries stream=width,height -of csv=p=0:s=x "$file" | head -n 1)
    if [ -z "$resolution" ]; then
        echo "Could not determine resolution for $file. Skipping."
        continue
    fi

    width=$(echo $resolution | cut -d'x' -f1)
    height=$(echo $resolution | cut -d'x' -f2)

    scaled_width=$(awk "BEGIN {print int($width * $scale_factor)}")
    scaled_height=$(awk "BEGIN {print int($height * $scale_factor)}")

    output="$subdirectory/$output_file"

    if [[ "$inter_only" =~ ^[Nn]$ ]]; then
        ffmpeg -hwaccel vaapi -vaapi_device /dev/dri/renderD128 -r 25 -i "$file" -vf "format=nv12,hwupload,scale_vaapi=${scaled_width}:${scaled_height}" -map 0:v -c:v h264_vaapi -bf 0 -rc constqp -qp "$qp_val" -an "$output"
        else
        ffmpeg -hwaccel vaapi -vaapi_device /dev/dri/renderD128 -r 25 -i "$file" -vf "format=nv12,hwupload,scale_vaapi=${scaled_width}:${scaled_height}" -c:v h264_vaapi -g 1 -bf 0 -qp "$qp_val" -an "$output"
    fi

done
echo
echo "Finished. Happy editing!"