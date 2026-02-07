#!/bin/bash
WHERE_AM_I="$(cd `dirname -- $0` && pwd)"

SYSTEMD="$HOME/.config/systemd/user"
SERVICE="$SYSTEMD/mover.service"
TIMER="$SYSTEMD/mover.timer"
INSTALL_PATH="$WHERE_AM_I"

we_good(){
    if [ $1 -ne 0 ]; then
        echo $2
        exit $3
    fi
}

if [[ "${WHERE_AM_I##*/}" != "mover" ]]; then
    echo "Error(20). Script must be run from 'Mover' directory."
    exit 20
fi

to_delete=("$SERVICE" "$TIMER" "$INSTALL_PATH")

read -r -p "Are certain that you want to unistall Mover?(y,n)" ANSWER
if [[ "${ANSWER,,}" == "y"* ]]; then
    echo "Stopping service..."
    systemctl --user disable --now mover.timer 2> /dev/null
    we_good $? "Error[21]: Failed to disable the timer" 21
    cd "$HOME" || exit 1

    for plik in "${to_delete[@]}"; do
        if [[ -e $plik ]]; then
            echo "Removing "$plik" ..."
            rm -rf "$plik"
            if [ $? -ne 0 ];then
                echo "Error(10): Couldn't remove $plik"
                continue
            fi
            echo "-----Success! Removed ${plik}!-----"
        else
            echo "Couldn't find $plik. Skipping..."
        fi
    done

    systemctl --user daemon-reload
    we_good $? "Error[16]: Failed to reload systemd daemon" 16

    echo "-----Success! Removed Mover-----"
    exit 0
else
    echo "Uninstallation cancelled!"
    exit 1
fi
