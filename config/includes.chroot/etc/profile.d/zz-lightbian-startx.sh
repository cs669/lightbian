# Start the desktop when you log in on the first console. No login manager.
# Going through Xsession means ~/.Xresources (text size) gets loaded.
if [ -z "$DISPLAY" ] && [ "$(tty)" = /dev/tty1 ]; then
  exec startx /etc/X11/Xsession /usr/bin/icewm-session
fi
