# Mover

Mover is a system tool that sorts files from the Downloads folder based on their extensions. Written in Bash, it runs in the background (via Systemd), automatically moving files to the following directories: Documents, Images, Videos, Sounds, Archive, Programming, and Other. It creates a subfolder matching the file extension within these locations. The operation is performed at a user-specified time. It also automatically removes old logs when its size crosses 1MiB.

## Project structure

* **`main.sh`** – the main script responsible for sorting files. It saves logs (and errors) to `history.log`.
* **`install.sh`** – a script that moves files to the selected directory and creates `mover.timer` and `mover.service` files to automate the process. It also ensures integrity by checking if Mover is already installed.
* **`uninstall.sh`** – a script that uninstalls the entire program. It performs checks to ensure that only the Mover folder is removed.

## Installation

1. Download `mover.zip`.
2. Unzip the folder:
   
   ```bash
   unzip mover.zip
    ```
3. Change directory
   ```bash
   cd mover
    ```
4. Add execute and read permissions to install.sh:
   ```bash
   chmod u+rx ./install.sh
    ```
5. Run the installtion script:
   ```bash
   ./install.sh
    ```
## Uninstalltion
1. Run the uninstalltion script in the mover folder:
   ```bash
   ./uninstall.sh
   ```

## Requirements
- Bash
- Systemd
