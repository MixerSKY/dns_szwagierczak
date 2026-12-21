#!/bin/bash
# Test serwera DNS po wdrożeniu (wspólne kryteria testów):
#   A www.szwagierczak.lan -> adres PROD, PTR adresu PROD -> prod.szwagierczak.lan.,
#   numer seryjny SOA zgodny z plikiem strefy w obrazie, który miał zostać wdrożony.
# Użycie: testy/test_dns.sh <obraz:tag>
set -u
OBRAZ_TAG=$1
SERWER=127.0.0.1
IP_PROD=10.0.10.104
OCZEKIWANY_SERIAL=$(docker run --rm "$OBRAZ_TAG" named-checkzone szwagierczak.lan /etc/bind/db.szwagierczak.lan | grep -oP 'loaded serial \K[0-9]+')
echo "Oczekiwany numer seryjny SOA (z obrazu $OBRAZ_TAG): $OCZEKIWANY_SERIAL"
for proba in 1 2 3 4 5 6; do
  A=$(dig @"$SERWER" www.szwagierczak.lan A +short)
  PTR=$(dig @"$SERWER" -x "$IP_PROD" +short)
  SERIAL=$(dig @"$SERWER" szwagierczak.lan SOA +short | awk '{print $3}')
  echo "Próba $proba: A www=$A, PTR $IP_PROD=$PTR, SOA serial=$SERIAL"
  if [ "$A" = "$IP_PROD" ] && [ "$PTR" = "prod.szwagierczak.lan." ] && [ "$SERIAL" = "$OCZEKIWANY_SERIAL" ]; then
    echo "TEST OK"
    exit 0
  fi
  sleep 5
done
echo "TEST NIEUDANY"
exit 1
