# Coeur IMS sur Kamailio 6.1 (installation native, Ubuntu 24.04)

TP ESMT Dakar, Reseaux Telecoms Multiservices (Pr Boudal Niang).
Composants : 3 instances Kamailio (P-CSCF, I-CSCF, S-CSCF), HSS PyHSS, DNS bind9, MariaDB, Redis.

## Environnement de test
- VM VirtualBox, Ubuntu 24.04.4 LTS, 4 CPU, 4 Go RAM, 40 Go, reseau NAT
- Adresse du serveur : `10.0.2.15` (a adapter : variable `IP` dans `scripts/00-env.sh`)
- Domaine IMS : `ims.mnc001.mcc001.3gppnetwork.org` (MCC 001, MNC 01)

## Ports
| Fonction | SIP | Diameter |
|---|---|---|
| P-CSCF | 5060 | 3871 |
| I-CSCF | 4060 | 3869 |
| S-CSCF | 6060 | 3870 |
| HSS PyHSS | - | 3868 (API REST 8080) |

## Procedure de reproduction
Tout se lance en root (`sudo -i`) sur une Ubuntu 24.04 neuve, avec Internet.
Executer les scripts dans l'ordre, en verifiant le controle indique avant de passer au suivant.

```bash
git clone <URL_DU_DEPOT> && cd ims-kamailio-esmt
nano scripts/00-env.sh        # adapter IP si besoin
source scripts/00-env.sh
bash scripts/01-paquets-et-kamailio.sh   # 20 a 40 min (compilation)
bash scripts/02-dns.sh
bash scripts/03-mariadb.sh
bash scripts/04-pyhss-install.sh
```
Lancer ensuite PyHSS dans **trois terminaux** (ne pas faire Ctrl+C) :
```bash
cd /opt/pyhss && source .venv/bin/activate && cd services
python3 diameterService.py     # terminal 1
python3 hssService.py          # terminal 2
python3 apiService.py          # terminal 3
```
Puis :
```bash
bash scripts/05-cscf-config.sh
bash scripts/06-services.sh
bash scripts/07-abonnes.sh
bash scripts/08-test-register.sh
```

## Controles attendus
| Etape | Commande | Attendu |
|---|---|---|
| 1 | `kamailio -v` ; `ls /usr/local/lib64/kamailio/modules \| grep -c '^ims_'` | 6.1.x ; 11 |
| 2 | `dig +short SRV _sip._udp.ims.mnc001.mcc001.3gppnetwork.org` | `0 0 4060 icscf...` |
| 3 | `mysql -e "SELECT * FROM s_cscf" icscf` | 1 ligne S-CSCF |
| 4 | `ss -ltnp \| grep -E '3868\|8080'` | 2 lignes |
| 5 | `kamailio -c -f /etc/kamailio_<x>cscf/kamailio.cfg` | `config file ok` (x3) |
| 6 | `systemctl is-active kamailio-ims@{icscf,scscf,pcscf}` ; `ss -tnp \| grep :3868 \| grep kamailio` | 3x active ; 2 ESTAB |
| 7 | `scripts/08-test-register.sh` | `401 ... AKAv1-MD5` |

## Resultats et limites
- Valide : REGISTER -> 401 avec defi AKA ; sequence Diameter UAR/UAA puis MAR/MAA visible avec tshark.
- Non teste : enregistrement complet (200 OK, SAR/SAA) et appel 10001 -> 10002 (SIPp ne calcule pas la reponse AKA ; il faut un client IMS-AKA ou une SIM).
- Non teste : RTPEngine (non installe). Le P-CSCF envoie des OPTIONS sans reponse vers le port 5070.
- Options desactivees dans le P-CSCF : `WITH_RX`, `WITH_RX_REG`, `WITH_RX_CALL` (pas de PCRF), `WITH_IPSEC` (pas de smartphone VoLTE).

## Ecarts par rapport au HOWTO du cours
- `libmariadb-dev` + `libmariadb-dev-compat` au lieu de `libmysqlclient-dev`.
- `$f-create.sql` (le HOWTO contient `$fcreate.sql`).
- Unite systemd nommee `kamailio-ims@.service` partout.

## Securite
Mots de passe d'exemple (`heslo`), cles Ki/OPc de test, API PyHSS ouverte : plateforme de TP uniquement.
