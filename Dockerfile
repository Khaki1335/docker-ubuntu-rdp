FROM ubuntu:24.04
##
# Common setting
##
ENV DEBIAN_FRONTED=nointeractive

RUN apt-get update && \
    apt-get upgrade -y && \
    apt-get install -y \
        openssl \
        sudo \
        wget


##
# Hostname setting
##
ARG HOSTNAME="ubuntu-rdp"
ENV HOSTNAME=${HOSTNAME}


##
# Locale and language setting
##
RUN apt-get install -y \
        fonts-takao \
        ibus-mozc \
        language-pack-ja \
        language-pack-ja-base

ARG LANG="ja_JP.UTF-8"
ARG TZ="Asia/Tokyo"
ENV LANG=${LANG} \
    TZ=${TZ}

RUN ln -snf /usr/share/zoneinfo/$TZ /etc/localtime && \
    echo $TZ > /etc/timezone && \
    locale-gen $LANG && \
    echo LANG=$LANG >> /etc/default/locale


##
# Desktop setting
##
RUN apt-get install -y \
    dbus-x11 \
    xfce4 \
    xfce4-goodies \
    xfce4-terminal
COPY ./config/x/.xprofile /etc/skel/.xprofile


##
# RDP setting
##
RUN apt-get install -y xrdp
COPY ./config/xrdp/startwm.sh /etc/xrdp/startwm.sh
RUN chmod +x /etc/xrdp/startwm.sh


##
# Supervisor setting
##
RUN apt-get install -y supervisor
COPY ./config/supervisor/main.conf /etc/supervisor/conf.d/main.conf

##
# User setting
##
ARG USERNAME="user"
ENV USERNAME=${USERNAME}
ARG USER_PASSWORD="password"
ENV USER_PASSWORD=${USER_PASSWORD}

RUN useradd -m ${USERNAME} -s /bin/bash && \
    gpasswd -a ${USERNAME} sudo && \
    echo ${USERNAME}:${USER_PASSWORD} | chpasswd


##
# Preinstall software
##

# Firefox
RUN wget -q https://packages.mozilla.org/apt/repo-signing-key.gpg -O- | sudo tee /etc/apt/keyrings/packages.mozilla.org.asc > /dev/null && \
    gpg -n -q --import --import-options import-show /etc/apt/keyrings/packages.mozilla.org.asc | awk '/pub/{getline; gsub(/^ +| +$/,""); if($0 == "35BAA0B33E9EB396F59CA838C0BA5CE6DC6315A3") print "\nThe key fingerprint matches ("$0").\n"; else print "\nVerification failed: the fingerprint ("$0") does not match the expected one.\n"}'

COPY ./config/apt/sources/* /etc/apt/sources.list.d/
COPY ./config/apt/preferences/* /etc/apt/preferences.d/

RUN apt-get update && \
    apt-get install -y \
        git \
        tig \
        firefox \
        vim

##
# Cleanup
##
RUN apt-get clean && \
    apt-get autoremove && \
    rm -rf /var/cache/apt/archives/* /var/lib/apt/lists/*

EXPOSE 3389
CMD ["bash", "-c", "/usr/bin/supervisord -c /etc/supervisor/supervisord.conf"]
