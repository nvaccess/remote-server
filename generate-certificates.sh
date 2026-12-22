#!/bin/sh

set -eu
umask 077

directory=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
directory="$directory/.dev-certs"
host=${1:-localhost}

if [ "$#" -gt 1 ]; then
	echo "Usage: sh generate-certificates.sh [hostname-or-ip]" >&2
	exit 1
fi

case "$host" in
	''|*[!a-zA-Z0-9.:-]*)
		echo "Invalid hostname or IP address: $host" >&2
		exit 1
		;;
	*:*|*[!0-9.]*)
		case "$host" in
			*:*) san="IP:$host" ;;
			*) san="DNS:$host" ;;
		esac
		;;
	*) san="IP:$host" ;;
esac

mkdir -p -- "$directory"

for file in cert privkey chain; do
	if [ -e "$directory/$file" ] || [ -L "$directory/$file" ]; then
		echo "Refusing to overwrite $directory/$file" >&2
		exit 1
	fi
done

tmpdir=$(mktemp -d "$directory/.tls.XXXXXXXX")
cleanup() {
	rm -f -- "$tmpdir/cert" "$tmpdir/privkey" "$tmpdir/chain"
	rmdir -- "$tmpdir"
}
trap cleanup EXIT

openssl req -x509 -newkey rsa:3072 -sha256 -nodes -days 7 \
	-keyout "$tmpdir/privkey" -out "$tmpdir/cert" \
	-subj "/CN=Development TLS certificate" -addext "subjectAltName=$san" \
	-addext "basicConstraints=critical,CA:FALSE" \
	-addext "keyUsage=critical,digitalSignature,keyEncipherment" \
	-addext "extendedKeyUsage=serverAuth"
cp "$tmpdir/cert" "$tmpdir/chain"
chmod 640 "$tmpdir/privkey"
chmod 644 "$tmpdir/cert" "$tmpdir/chain"

ln "$tmpdir/privkey" "$directory/privkey"
ln "$tmpdir/cert" "$directory/cert"
ln "$tmpdir/chain" "$directory/chain"
echo "Created a self-signed certificate for $host in $directory."
