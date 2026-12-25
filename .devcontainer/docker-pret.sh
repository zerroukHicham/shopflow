#!/usr/bin/env bash
# Attend que Docker (docker-in-docker) soit prêt. Plan de secours : si le démon n'a pas pu
# démarrer à cause d'iptables « legacy » (noyau qui ne le supporte pas), on bascule sur
# iptables-nft et on relance le démon. Code de sortie 0 = Docker prêt.
attendre() { for _ in $(seq 1 "$1"); do docker info >/dev/null 2>&1 && return 0; sleep 2; done; return 1; }

attendre 30 && exit 0

if grep -qs "iptables" /tmp/dockerd.log; then
  echo "(*) Docker : bascule sur iptables-nft et redémarrage du démon"
  sudo update-alternatives --set iptables /usr/sbin/iptables-nft >/dev/null 2>&1 || true
  sudo update-alternatives --set ip6tables /usr/sbin/ip6tables-nft >/dev/null 2>&1 || true
  sudo pkill dockerd >/dev/null 2>&1; sudo pkill containerd >/dev/null 2>&1; sleep 2
  sudo rm -f /var/run/docker.pid
  sudo sh -c 'nohup dockerd > /tmp/dockerd.log 2>&1 &'
  attendre 30 && { echo "(*) Docker prêt"; exit 0; }
fi
echo "(!) Docker ne démarre pas. Journal : tail -30 /tmp/dockerd.log"
exit 1
