#!/bin/bash
set -e
: "${IP:?faire source scripts/00-env.sh}"
systemctl enable --now redis-server
cd /opt
[ -d pyhss ] || git clone https://github.com/nickvsnetworking/pyhss
cd pyhss
python3 -m venv .venv
. .venv/bin/activate
pip3 install -r requirements.txt
# Lignes 7 (bind_ip hss), 13 (OriginHost), 16 (OriginRealm), 114 (bind_ip api)
# verifiees sur la version utilisee. Les controler avant modification :
grep -nE 'bind_ip|OriginHost|OriginRealm' config.yaml
sed -i "7s|\[\"127.0.0.1\"\]|[\"$IP\"]|" config.yaml
sed -i '13s|"hss01"|"hss.ims.mnc001.mcc001.3gppnetwork.org"|' config.yaml
sed -i '16s|"epc.mnc001.mcc001.3gppnetwork.org"|"ims.mnc001.mcc001.3gppnetwork.org"|' config.yaml
sed -i '114s|"127.0.0.1"|"0.0.0.0"|' config.yaml
sed -n '7p;13p;16p;114p' config.yaml
echo "Lancer maintenant les 3 services PyHSS (voir README)."
