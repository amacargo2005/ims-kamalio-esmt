#!/bin/bash
set -e
: "${API:?faire source scripts/00-env.sh}"
P=$(dirname "$0")/../pyhss
put() { curl -s -X PUT "$API/$1" -H 'Content-Type: application/json' -d "$2"; echo; }
while read -r l; do put apn/ "$l"; done < $P/apn.json
for n in 1 2; do
  put auc/ "$(cat $P/auc$n.json)"
  put subscriber/ "$(cat $P/sub$n.json)"
  put ims_subscriber/ "$(cat $P/ims$n.json)"
done
curl -s $API/subscriber/imsi/001010000010001 | head -c 200; echo
curl -s $API/subscriber/imsi/001010000010002 | head -c 200; echo
