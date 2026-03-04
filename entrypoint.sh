#!/bin/bash

##
# Hostname setting
##
HOSTNAME=${HOSTNAME:-"ubuntu-rdp"}


##
# User settings
##
USERNAME=${USERNAME:-"user"}
USER_PASSWORD=${USER_PASSWORD:-"password"}

useradd -m ${USERNAME} -s /bin/bash
gpasswd -a ${USERNAME} sudo
echo ${USERNAME}:${USER_PASSWORD} | chpasswd

/usr/bin/supervisord -c /etc/supervisor/supervisord.conf
