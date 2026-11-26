#!/usr/bin/env bash
# Épreuve du feu - simulation de compromission d'un conteneur web (cible : conteneur "web")
set -u
WEB=web
step() { echo; echo "[$(date +%T)] ▶ $*"; }
docker inspect "$WEB" >/dev/null 2>&1 || { echo "Conteneur '$WEB' introuvable : lancer 'docker compose up -d'"; exit 1; }

if [ "${1:-}" = "--cleanup" ]; then
  docker exec "$WEB" sh -c 'rm -f /usr/bin/backdoor /tmp/miner /tmp/evil.sh; rm -rf /root/.ssh'
  echo "Nettoyage effectué."; exit 0
fi

step "1/4  Shell suspect dans le conteneur web (équivalent docker exec -it web /bin/sh)"
docker exec "$WEB" /bin/sh -c 'id; hostname; uname -a'
sleep 2

step "2/4  Lecture non autorisée de /etc/shadow et d'une clé SSH privée"
docker exec "$WEB" sh -c 'cat /etc/shadow > /dev/null'
docker exec "$WEB" sh -c 'mkdir -p /root/.ssh && echo "FAKE-KEY-DEMO" > /root/.ssh/id_rsa && cat /root/.ssh/id_rsa > /dev/null'
sleep 2

step "3/4  Exécution d'un binaire suspect depuis /tmp"
docker exec "$WEB" sh -c 'cp /bin/busybox /tmp/miner && /tmp/miner true; printf "#!/bin/sh\necho pwned\n" > /tmp/evil.sh && chmod +x /tmp/evil.sh && /tmp/evil.sh'
sleep 2

step "4/4  Ecriture d'une porte derobee dans /usr/bin (alteration de binaire)"
docker exec "$WEB" sh -c 'printf "#!/bin/sh\necho backdoor\n" > /usr/bin/backdoor && chmod +x /usr/bin/backdoor'
sleep 10

step "Détections Falco (dernière minute)"
docker logs --since 1m falco 2>&1 | grep '"rule":"Lab ' | \
  sed -E 's/.*"output":"([^"]*)".*"priority":"([^"]*)".*"rule":"([^"]*)".*/[\2] \3\n    \1/' | head -40
echo
echo "Preuves : Falcosidekick-UI http://127.0.0.1:2802 | Mailpit http://127.0.0.1:8027 | Grafana http://127.0.0.1:3001"
echo "Nettoyage : ./scenario.sh --cleanup"
