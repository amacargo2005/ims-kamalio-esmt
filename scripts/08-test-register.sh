#!/bin/bash
: "${IP:?faire source scripts/00-env.sh}"
cd "$(dirname "$0")/../sipp"
# Capture optionnelle (autre terminal) :
# tshark -i any -f "port 5060 or port 4060 or port 6060 or port 3868" -w /root/reg.pcap
sipp -sf reg401.xml $IP:5060 -i $IP -p 5090 -m 1 -trace_msg
grep -h -E 'WWW-Authenticate|401' reg401_*_messages.log | head
# Lecture d'une capture :
# tshark -r /root/reg.pcap -d tcp.port==3868,diameter -Y "sip || diameter"
