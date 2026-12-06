# Start the desktop when you log in on the first console. No login manager.
if [ -z "$DISPLAY" ] && [ "$(tty)" = /dev/tty1 ]; then
  exec startx
fi
