FROM ubuntu:24.04
##
# Common setting
##

RUN DEBIAN_FRONTEND=noninteractive apt-get update && \
    apt-get upgrade -y && \
    apt-get install -y \
        openssl \
        sudo \
        wget


##
# Locale and language setting
##
RUN DEBIAN_FRONTEND=noninteractive apt-get update && \
    apt-get install -y \
        fonts-takao \
        ibus-mozc \
        mozc-utils-gui \
        language-pack-ja \
        language-pack-ja-base && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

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
RUN DEBIAN_FRONTEND=noninteractive apt-get update && \
    apt-get install -y \
    dbus-x11 \
    xfce4 \
    xfce4-goodies \
    xfce4-terminal && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*
COPY ./config/x/.xprofile /etc/skel/.xprofile


##
# RDP setting
##
RUN DEBIAN_FRONTEND=noninteractive apt-get update && \
    apt-get install -y xrdp && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*
COPY ./config/xrdp/startwm.sh /etc/xrdp/startwm.sh
RUN chmod +x /etc/xrdp/startwm.sh


##
# Supervisor setting
##
RUN DEBIAN_FRONTEND=noninteractive apt-get update && \
    apt-get install -y supervisor && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*
COPY ./config/supervisor/main.conf /etc/supervisor/conf.d/main.conf

##
# Preinstall software
##

# Firefox
RUN wget -q https://packages.mozilla.org/apt/repo-signing-key.gpg -O- | sudo tee /etc/apt/keyrings/packages.mozilla.org.asc > /dev/null && \
    gpg -n -q --import --import-options import-show /etc/apt/keyrings/packages.mozilla.org.asc | awk '/pub/{getline; gsub(/^ +| +$/,""); if($0 == "35BAA0B33E9EB396F59CA838C0BA5CE6DC6315A3") print "\nThe key fingerprint matches ("$0").\n"; else print "\nVerification failed: the fingerprint ("$0") does not match the expected one.\n"}'

COPY ./config/apt/sources/* /etc/apt/sources.list.d/
COPY ./config/apt/preferences/* /etc/apt/preferences.d/

RUN DEBIAN_FRONTEND=noninteractive apt-get update && \
    apt-get install -y \
        git \
        tig \
        firefox \
        vim && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

##
# Cleanup
##
RUN DEBIAN_FRONTEND=noninteractive apt-get autoremove

##
# Entrypoint settings
##
COPY entrypoint.sh /usr/bin/entrypoint.sh
RUN chmod +x /usr/bin/entrypoint.sh

EXPOSE 3389
ENTRYPOINT ["/usr/bin/entrypoint.sh"]
