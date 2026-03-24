1. While still in the ISO (before rebooting):

Connect to the internet (on the ISO, use nmtui or iwctl).

Mount your drive: mount /dev/sdXX /mnt (where your Artix root is).

Download the script directly into your new home folder:

Bash
curl -L https://your-link.com/artix-fullsetup.sh -o /mnt/home/youruser/artix-fullsetup.sh
Reboot into the disk


2. The "First Boot" Workflow
Boot from Disk: Log in with the user you created during the chroot phase (or as root).

Get the Script: Since you won't have a browser yet, you can either:

Copy it to a USB stick beforehand.

Use curl or wget if you've uploaded it to a Pastebin/GitHub.

Write it manually using vi or nano.

Run it:

Bash
chmod +x artix-fullsetup.sh
./artix-fullsetup.sh


3. The Final Handshake: After the script finishes, perform these three manual steps to lock everything in:

# Ensure your user can access the GPU/Seat
sudo usermod -aG seat,video,render $USER

# Set Zsh as your default shell
chsh -s /bin/zsh

# Reboot to let Dinit and Turnstile take over
sudo reboot
