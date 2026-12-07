#!/bin/bash
set -e
: "${IP:?faire source scripts/00-env.sh}"
D=$(dirname "$0")/../dns
Z=/etc/bind/ims.mnc001.mcc001.3gppnetwork.org
sed "s/__IP__/$IP/g" $D/zone.template > $Z
grep -q 'ims.mnc001.mcc001' /etc/bind/named.conf.local || cat >> /etc/bind/named.conf.local << EOT
zone "ims.mnc001.mcc001.3gppnetwork.org" {
 type master;
 file "$Z";
};
EOT
cp $D/named.conf.options /etc/bind/named.conf.options
named-checkconf
named-checkzone ims.mnc001.mcc001.3gppnetwork.org $Z
systemctl restart bind9
mkdir -p /etc/systemd/resolved.conf.d
printf '[Resolve]\nDNS=%s\nDomains=ims.mnc001.mcc001.3gppnetwork.org\n' "$IP" > /etc/systemd/resolved.conf.d/ims.conf
systemctl restart systemd-resolved
sleep 2
dig +short scscf.ims.mnc001.mcc001.3gppnetwork.org
dig +short SRV _sip._udp.ims.mnc001.mcc001.3gppnetwork.org
