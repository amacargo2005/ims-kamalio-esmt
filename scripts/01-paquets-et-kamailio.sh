#!/bin/bash
set -e
hostnamectl set-hostname ims
apt update
DEBIAN_FRONTEND=noninteractive apt install -y git build-essential bison flex pkg-config make \
 libmariadb-dev libmariadb-dev-compat libxml2-dev libssl-dev libcurl4-openssl-dev \
 libpcre2-dev libsctp-dev libmnl-dev libjansson-dev libevent-dev libunistring-dev uuid-dev \
 mariadb-server bind9 bind9-utils dnsutils redis-server python3-venv python3-dev \
 sip-tester sngrep tshark curl
mkdir -p /usr/local/src && cd /usr/local/src
[ -d kamailio ] || git clone --depth 1 -b 6.1 https://github.com/kamailio/kamailio
cd kamailio
make cfg prefix=/usr/local include_modules="db_mysql cdp cdp_avp ims_auth ims_charging ims_dialog ims_icscf ims_ipsec_pcscf ims_isc ims_qos ims_registrar_pcscf ims_registrar_scscf ims_usrloc_pcscf ims_usrloc_scscf presence pua xmlrpc tls websocket sctp db_cluster dispatcher enum siptrace rtpengine sqlops statistics outbound"
make -j"$(nproc)" all
make install
adduser --quiet --system --group --disabled-password --no-create-home kamailio || true
mkdir -p /var/run/kamailio_pcscf /var/run/kamailio_icscf /var/run/kamailio_scscf
chown kamailio:kamailio /var/run/kamailio_*
kamailio -v | head -1
echo "modules ims_ : $(ls /usr/local/lib64/kamailio/modules | grep -c '^ims_') (11 attendus)"
