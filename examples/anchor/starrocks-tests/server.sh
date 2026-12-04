#!/bin/bash
# A StarRocks server for the tests: one frontend and two backends on one host, in a GitHub codespace on this repository
# (4 cores, 16 GB; the default image, Ubuntu 24.04). It is what spike.sql ran on, on 2026-12-04.
#
#   gh codespace create -R Roenbaeck/sisula -b master -m standardLinux32gb
#   gh codespace cp -c <name> examples/anchor/starrocks-tests/server.sh remote:/tmp/server.sh
#   gh codespace ssh -c <name> -- 'bash /tmp/server.sh'
#
# It goes into /tmp/sr, on the codespace's large disk, which a stop of the codespace empties: run it again after one.
# Then: mysql -h 127.0.0.1 -P 9030 -u root
set -e
VERSION=4.1.8
R=/tmp/sr/StarRocks-$VERSION-ubuntu-amd64
export JAVA_HOME=/usr/lib/jvm/java-17-openjdk-amd64

# JDK 17 (the image has 21 and 25) and the MySQL client
sudo apt-get update -qq
sudo DEBIAN_FRONTEND=noninteractive apt-get install -y -qq openjdk-17-jdk-headless mysql-client > /dev/null

mkdir -p /tmp/sr
if [ ! -d $R ]; then
  wget -q https://releases.starrocks.io/starrocks/StarRocks-$VERSION-ubuntu-amd64.tar.gz -O /tmp/sr/sr.tar.gz
  tar xzf /tmp/sr/sr.tar.gz -C /tmp/sr
  rm /tmp/sr/sr.tar.gz
  cd $R
  # the frontend: a smaller heap, loopback only, one replica (two replicas cannot be on one host)
  sed -i 's/-Xmx8192m/-Xmx3072m/' fe/conf/fe.conf
  printf 'JAVA_HOME = %s\npriority_networks = 127.0.0.1/32\ndefault_replication_num = 1\n' $JAVA_HOME >> fe/conf/fe.conf
  mkdir -p fe/meta
  # the second backend is a copy of the first, with its own ports
  cp -r be be2
  sed -i -e 's/^be_port = 9060/be_port = 9061/' -e 's/^be_http_port = 8040/be_http_port = 8041/' \
         -e 's/^heartbeat_service_port = 9050/heartbeat_service_port = 9051/' -e 's/^brpc_port = 8060/brpc_port = 8061/' \
         -e 's/^starlet_port = 9070/starlet_port = 9071/' be2/conf/be.conf
  for b in be be2; do
    printf 'JAVA_HOME = %s\npriority_networks = 127.0.0.1/32\nmem_limit = 4G\n' $JAVA_HOME >> $b/conf/be.conf
    mkdir -p $b/storage
  done
fi

cd $R
ulimit -n 524288 2>/dev/null || true
fe/bin/start_fe.sh --daemon
be/bin/start_be.sh --daemon
be2/bin/start_be.sh --daemon

M="mysql -h 127.0.0.1 -P 9030 -u root"
for i in $(seq 1 60); do $M -e "SELECT 1" > /dev/null 2>&1 && break; sleep 3; done
$M -e "ALTER SYSTEM ADD BACKEND '127.0.0.1:9050', '127.0.0.1:9051'" 2>/dev/null || true
for i in $(seq 1 30); do
  [ "$($M -N -B -e "SHOW BACKENDS" | awk -F'\t' '{print $9}' | grep -c true)" = 2 ] && break; sleep 2
done
$M -e "SELECT current_version()"
$M -e "SHOW BACKENDS\G" | grep -E "BackendId|HeartbeatPort|Alive"
