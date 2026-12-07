#!/bin/bash
set -e
: "${IP:?faire source scripts/00-env.sh}"
SRC=/usr/local/src/kamailio/misc/examples/ims
for x in pcscf icscf scscf; do
  rm -rf /etc/kamailio_$x
  cp -r $SRC/$x /etc/kamailio_$x
  (cd /etc/kamailio_$x && for f in *.sample; do mv "$f" "${f%.sample}"; done)
done
grep -rl '11\.22\.33\.44' /etc/kamailio_* | xargs -r sed -i "s/11\.22\.33\.44/$IP/g"
sed -i "s/10\.4\.128\.21/$IP/" /etc/kamailio_pcscf/pcscf.cfg
echo "occurrences restantes de 11.22.33.44 : $(grep -rn '11\.22\.33\.44' /etc/kamailio_* | wc -l)"
# P-CSCF sans reseau mobile : Rx et IPsec desactives
sed -i -E 's/^#!define (WITH_RX|WITH_RX_REG|WITH_RX_CALL|WITH_IPSEC)$/##!define \1/' /etc/kamailio_pcscf/pcscf.cfg
grep -nE '^##?!define WITH_(RX|IPSEC)' /etc/kamailio_pcscf/pcscf.cfg
# S-CSCF : passerelles d'un operateur reel injoignables
sed -i 's/^1 sip:/#1 sip:/' /etc/kamailio_scscf/dispatcher.list
for x in icscf scscf pcscf; do
  kamailio -c -f /etc/kamailio_$x/kamailio.cfg 2>&1 | grep -iE 'config file ok|error|unknown'
done
