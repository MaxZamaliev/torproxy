#!/bin/bash
set -eu;

echo "Starting privoxy"
/usr/sbin/privoxy /etc/privoxy/config

echo "Generating obsf4 bridges list"
/opt/tor-relay-scanner.pyz --torrc --outfile /app/torrc.bridges --preferred-country=-ru,-ua,-by --ssl

echo "Starting tor"
/usr/sbin/tor
