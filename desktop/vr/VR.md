# VR

Starts and stops monado:
systemctl stop monado.service --user
systemctl start monado.service --user

Follow monado logs:
journalctl --user -e -f -u monado.service

Reset tracker info
rm -rf ~/.config/libsurvive
