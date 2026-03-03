#!/bin/sh

if test -r /etc/profile; then
    . /etc/profile
fi

if test -r ~/.profile; then
    . ~/.profile
fi

if test -r ~/.xprofile; then
    . ~/.xprofile
fi

exec /usr/bin/xfce4-session
