#!/bin/bash
WHERE_AM_I="$(cd `dirname -- $0` && pwd)"
DIRECTORY=$HOME/Downloads
HISTORY_LOG="$WHERE_AM_I/history.log"

Folders="Documents Images Videos Sounds Archive Programming Other"

check_file_size(){
    max_size_kb=1024
    if [[ -f "$1" ]]; then
        rozmiar=$(du "$1" | cut -f1)
        if (( $rozmiar >= $max_size_kb )); then
            tail -n 2000 "$1" > "$1.tmp"
            mv "$1.tmp" "$1"
            log_msg "Removed old logs!"
        fi
    fi
}

log_msg(){
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" >> $HISTORY_LOG
}

create_folder(){
    mkdir -p "$1"
    if [ $? -ne 0 ]; then
        log_msg "Error[18] Couldn't create folder!"
    fi
}


if [[ ! -d $DIRECTORY ]]; then
    log_msg "Error[18] Folder Downloads does not exist!"
    exit 18
fi

for folder in $Folders; do
    create_folder "$HOME"/"$folder"
done

i=0
shopt -s nullglob
log_msg "Starting sorting files!"

for plik in "$DIRECTORY"/*; do
    roz=${plik##*.}
    if [[ "$roz" == "$plik" ]]; then
        roz="???"
    else
        roz="${roz,,}"
    fi

    case "$roz" in
        crdownload|part|tmp|download|!ut)
            log_msg "Skipping temporary file: ${plik##*/}"
            continue ;;
        pdf|docx|doc|txt|odt|rtf|xlsx|xls|pptx|ppt|csv|md|epub|mobi|azw3|log|tex|wps|wpd|msg)
            Target="$HOME/Documents" ;;
        jpg|jpeg|png|gif|svg|webp|bmp|tiff|tif|heic|heif|raw|cr2|nef|arw|orf|ico|psd|ai|eps|indd)
            Target="$HOME/Images" ;;
        mp4|mkv|avi|mov|wmv|flv|webm|mpg|mpeg|m4v|3gp|ts|vob|ogv)
            Target="$HOME/Videos" ;;
        mp3|wav|flac|ogg|m4a|wma|aac|alac|aiff|mid|midi|opus|amr)
            Target="$HOME/Sounds" ;;
        zip|rar|tar|gz|7z|bz2|iso|img|dmg|pkg|xz|tgz|torrent)
            Target="$HOME/Archive" ;;
        sh|bash|py|js|html|css|c|cpp|h|hpp|exe|msi|deb|rpm|apk|jar|java|class|php|sql|xml|json|yaml|yml|rb|pl|go|rs|ts|swift|vbs|bat|ps1)
            Target="$HOME/Programming" ;;
        *)
            Target="$HOME/Other" ;;
    esac

    create_folder "$Target/$roz"
    rozmiar=$(du -h "$plik" | cut -f1)
    nazwa_pliku=${plik##*/}
    nazwa_pliku=${nazwa_pliku%.*}

    if [[ -f "$Target/$roz/$nazwa_pliku.$roz" ]]; then
        x=1
        while true; do
            if [[ -f "$Target/$roz/${nazwa_pliku}_$x.$roz" ]]; then
            (( x++ ))
            else
                nazwa_pliku="${nazwa_pliku}_$x.$roz"
                break
            fi
        done
    else
        nazwa_pliku="$nazwa_pliku.$roz"
    fi

    log_msg "Moving $nazwa_pliku of size $rozmiar to ${Target}/${roz}"
    mv "$plik" "$Target/$roz/$nazwa_pliku"
    if [ $? -ne 0 ]; then
        log_msg "Error[19] Couldn't move files to Downloads!"
    fi
    (( i++ ))
done

check_file_size "$HISTORY_LOG"

shopt -u nullglob
log_msg "Finished moving $i files"
