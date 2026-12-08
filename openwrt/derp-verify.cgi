#!/bin/sh
# /www/cgi-bin/derp-verify (optional, for self-hosted sing-box DERP with public IP)
[ "$REMOTE_ADDR" = "127.0.0.1" ] || { printf 'Status: 403 Forbidden\r\n\r\n'; exit 0; }
KEY=$(head -c 4096 | jsonfilter -e '@.NodePublic' 2>/dev/null)
case "$KEY" in
	nodekey:[0-9a-f]*)
		if [ -f /root/sb/derp-allow.txt ] && grep -Fxq -- "$KEY" /root/sb/derp-allow.txt; then
			printf 'Status: 200 OK\r\nContent-Type: application/json\r\n\r\n{"Allow":true}'
			exit 0
		fi
		;;
esac
printf 'Status: 200 OK\r\nContent-Type: application/json\r\n\r\n{"Allow":false}'
