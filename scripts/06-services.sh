#!/bin/bash
set -e
cp "$(dirname "$0")/../systemd/kamailio-ims@.service" /etc/systemd/system/
systemctl daemon-reload
for x in icscf scscf pcscf; do systemctl enable --now kamailio-ims@$x; sleep 3; done
systemctl is-active kamailio-ims@icscf kamailio-ims@scscf kamailio-ims@pcscf
ss -lunp | grep -oE '[0-9.]+:(4060|5060|6060)' | sort -u
ss -tnp | grep ':3868' | grep kamailio || echo "ATTENTION : pas de session Diameter vers le HSS"
