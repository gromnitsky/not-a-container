#!/bin/sh

set -e
command -v bwrap >/dev/null || { echo No bwrap installed 1>&2; exit 1; }

cmd=/bin/`basename "$0"`
: "${XDG_RUNTIME_DIR:=/run/user/`id -u`}"

__dirname=$(dirname "$(readlink -f "$0")")

exec bwrap --bind "$__dirname/container" / \
      --proc /proc --dev /dev --bind /sys /sys \
      --dev-bind-try /dev/dri /dev/dri --dev-bind-try /dev/snd /dev/snd \
      --bind /etc/passwd /etc/passwd \
      --bind /etc/group /etc/group \
      --bind /tmp /tmp \
      --bind-try /etc/resolv.conf /etc/resolv.conf \
      --bind-try /etc/X11/fontpath.d /etc/X11/fontpath.d \
      --bind-try /usr/share/fontconfig /usr/share/fontconfig \
      --bind-try /etc/fonts /etc/fonts \
      --bind-try /usr/share/fonts /usr/share/fonts \
      --bind-try "$XDG_RUNTIME_DIR" "$XDG_RUNTIME_DIR" \
      --bind "$HOME" "$HOME" \
      --bind "$PWD" /PARENT_WD --chdir /PARENT_WD \
      "$cmd" "$@"
