#!/bin/bash

echo "Starting installing automatic files mover from Downloads folder..."

WHERE_AM_I="$(cd `dirname -- $0` && pwd)"
SCRIPT_PATH="$WHERE_AM_I"/main.sh
UNINSTALL_PATH="$WHERE_AM_I"/uninstall.sh

SYSTEMD="$HOME/.config/systemd/user"
SERVICE="$SYSTEMD/mover.service"
TIMER="$SYSTEMD/mover.timer"
DEFAULT_PATH="$HOME/.local"

we_good(){
    if [ $1 -ne 0 ]; then
        echo $2
        exit $3
    fi
}

file_exists(){
    if [[ -f "$1" ]]; then
        echo "Checking the compatibility of found file..."
        if [[ $(sha256sum "$1" | cut -d ' ' -f 1) == $(sha256sum "$2" | cut -d ' ' -f 1) ]]; then
            echo "Found file is compatible!"
            return 0
        else
            echo "Found is incompatible!"
        fi
    fi
    cp "$2" "$1"
    we_good $? "Error[8]: Couldn't  copy $2 to $1" 8
}

if [[ ! -f "$SCRIPT_PATH" ]]; then
    echo "Error[1]: Couldn't find the path of main.sh!"
    exit 1
fi

if [[ ! -f "$UNINSTALL_PATH" ]]; then
    echo "Error[3]: Couldn't find the path of uninstall.sh!"
    exit 3
fi

if [[ ! -d "$SYSTEMD" ]]; then
    echo "Warning[0]: Systemd folder does not exist"
    echo "Creating "$SYSTEMD"..."
    mkdir -p "$SYSTEMD"
    we_good $? "Error[4]: Couldn't  create $SYSTEMD" 4
    echo "-----Success! Finished creating "$SYSTEMD"-----"
fi

while true; do
    echo  "Where do you want to install Mover?"
    read -r -p "Press enter to install on DEFAULT_PATH:$DEFAULT_PATH or enter your path" USER_PATH

    if [[ -z "$USER_PATH" ]]; then
        USER_PATH="$DEFAULT_PATH"
        if [[ ! -d "$USER_PATH" ]]; then
            echo "Default path does not exist."
            echo "Processing to create one..."
            if mkdir -p "$USER_PATH" 2> /dev/null; then
                echo "-----Success! Created default path-----"
                break
            else
                echo "Error[5]: Couldn't create default path"
                echo "Check permissions of $(whoami)"
                exit 5
            fi
        fi
        break
    fi
    USER_PATH="${USER_PATH/#\~/$HOME}"
    if [[ -d "$USER_PATH" ]]; then
        USER_PATH="$(readlink -f "$USER_PATH")"
        echo "You've chosen $USER_PATH"
        break
    else
        read -r -p "Warning[1]. $USER_PATH does not exist. Do you want to create it?(y/n)" ANSWER
        if [[ "${ANSWER,,}" == "y"* ]]; then
            if mkdir -p "$USER_PATH" 2> /dev/null; then
                USER_PATH="$(readlink -f "$USER_PATH")"
                echo "Success! Created $USER_PATH"
                break
            else
                echo "Error[6]: Couldn't create $USER_PATH"
                echo "Processing to start again..."
                continue
            fi
        else
            echo "Processing to start again..."
        fi
    fi
done
echo "Copying files to $USER_PATH..."

mkdir -p "$USER_PATH/mover"
we_good $? "Error[7]: Couldn't create $USER_PATH" 7

file_exists "$USER_PATH/mover/main.sh" "$SCRIPT_PATH"
file_exists "$USER_PATH/mover/uninstall.sh" "$UNINSTALL_PATH"
file_exists "$USER_PATH/mover/readme.md" "${WHERE_AM_I}/README.md"

SCRIPT_PATH="$USER_PATH/mover/main.sh"
UNINSTALL_PATH="$USER_PATH/mover/uninstall.sh"

chmod u+rx "$SCRIPT_PATH"
we_good $? "Error[10]: Couldn't change permissions $SCRIPT_PATH" 10
chmod u+rx "$UNINSTALL_PATH"
we_good $? "Error[11]: Couldn't change permissions $UNINSTALL_PATH" 11

echo "-----Success! Finished copying files to $USER_PATH!-----"

while true; do
    IFS= read -r -p "When should the programme move files from Downloads? (0-23): " USER_HOUR
    if [[ "$USER_HOUR" =~ ^[0-9]+$ ]] && [[ "${#USER_HOUR}" -le 2 ]]; then
        if (( USER_HOUR >= 0 && USER_HOUR <= 23 )); then
            break
        else
            echo "Error[12]: Number out of range!"
        fi
    else
        echo "Error[13]: Invalid input! Please enter 1 or 2 digits only."
    fi
done

FORMATTED_HOUR=$(printf "%02d" $USER_HOUR)
echo "-----Success! Hour set: ${FORMATTED_HOUR}!-----"

echo "Creating services in system..."

cat <<-EOF > "$SERVICE"
[Unit]
Description=Sorts Folder Downloads

[Service]
Type=oneshot
ExecStart="$SCRIPT_PATH"
EOF
if [ $? -ne 0 ]; then
	echo "Error[14]: Couldn't create $SERVICE "
	exit 14
fi
cat <<-EOF > "$TIMER"
[Unit]
Description=Executes mover.service every day on a specific hour

[Timer]
Unit=mover.service
OnCalendar=*-*-* ${FORMATTED_HOUR}:00:00
Persistent=true

[Install]
WantedBy=timers.target
EOF
if [ $? -ne 0 ]; then
        echo "Error[15]: Couldn't create $TIMER "
	exit 15
fi

echo "-----Success! Finished creating services in system!-----"

echo "Registering services in system..."

systemctl --user daemon-reload
we_good $? "Error[16]: Failed to reload systemd daemon" 16
systemctl --user enable --now mover.timer
we_good $? "Error[17]: Failed to enable/start the timer" 17

echo "-----Success! Finished installing Mover!-----"
echo "-----You can safely remove the installation files!-----"

exit 0
