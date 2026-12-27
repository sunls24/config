#!/bin/sh
set -e

REPO="sunls24/sing-box-small"
PROXY_HOST="192.168.2.1"
PROXY_PORT="8000"
export https_proxy="http://${PROXY_HOST}:${PROXY_PORT}"

DIR=$(cd "$(dirname "$0")" && pwd)
TMP_BIN="$DIR/sing-box.tmp"
trap 'rm -f "$TMP_BIN"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

fetch_location() {
	{
		printf 'HEAD %s HTTP/1.1\r\n' "$1"
		printf 'Host: github.com\r\nConnection: close\r\n\r\n'
	} |
		nc "$PROXY_HOST" "$PROXY_PORT" |
		tr -d '\r' |
		sed -n 's/^[Ll]ocation:[[:space:]]*//p' |
		head -n 1
}

if [ -n "$1" ]; then
	TAG="v${1#v}"
else
	LATEST_URL=$(fetch_location "https://github.com/${REPO}/releases/latest")
	TAG=${LATEST_URL##*/}
fi

case "$TAG" in
	v[0-9]*) ;;
	*)
		echo "invalid tag: $TAG" >&2
		exit 1
		;;
esac

VER=${TAG#v}
PKG="sing-box-${VER}-linux-arm64"
URL=$(fetch_location "https://github.com/${REPO}/releases/download/${TAG}/${PKG}.tar.gz")
[ -n "$URL" ] || {
	echo "fetch download url failed" >&2
	exit 1
}

uclient-fetch -O - "$URL" | tar -xzO -f - "${PKG}/sing-box" > "$TMP_BIN"
chmod +x "$TMP_BIN"
[ -f "$DIR/config.json" ] && "$TMP_BIN" check -c "$DIR/config.json"

mv -f "$TMP_BIN" "$DIR/sing-box"
"$DIR/sing-box" version
/etc/init.d/sb restart
