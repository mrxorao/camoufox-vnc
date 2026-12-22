#!/usr/bin/env bash
set -e

rm -f /tmp/.X99-lock /tmp/.X11-unix/X99

RES="${RESOLUTION_WIDTH:-1366}x${RESOLUTION_HEIGHT:-768}"
XVNC_ARGS=":99 -geometry ${RES} -depth 24 -rfbport 5900 -AlwaysShared -AcceptKeyEvents=1 -AcceptPointerEvents=1 -AcceptSetDesktopSize=1 -SendCutText=1 -AcceptCutText=1"

if [ -n "$VNC_PASSWORD" ]; then
    echo "[VNC] Enabling TigerVNC password protection..."
    mkdir -p /root/.vnc
    printf '%s\n' "$VNC_PASSWORD" | vncpasswd -f > /root/.vnc/passwd
    chmod 600 /root/.vnc/passwd
    exec Xvnc $XVNC_ARGS -SecurityTypes VncAuth -PasswordFile /root/.vnc/passwd
else
    echo "[VNC] Starting TigerVNC (Xvnc) without a password (direct access)."
    exec Xvnc $XVNC_ARGS -SecurityTypes None
fi
