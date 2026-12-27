#!/usr/bin/env bash
# Run as ludork on lcloud. Only the Nginx site setup requires sudo.
set -euo pipefail

fail() {
    printf 'XXMT2: %s\n' "$*" >&2
    exit 1
}

[[ $(id -un) == ludork && $HOME == /home/ludork ]] || fail 'Run as the ludork user on lcloud, without sudo.'
[[ $# == 1 ]] || fail 'Usage: bash setup-lcloud.sh --check | /path/to/xxmt2-webgl.pub'
site="$HOME/xxmt2"
server="$HOME/.local/bin/xxmt2-serve.mjs"
unit="$HOME/.config/systemd/user/xxmt2.service"
available=/etc/nginx/sites-available/xxmt2
enabled=/etc/nginx/sites-enabled/xxmt2
keyfile="$HOME/.ssh/authorized_keys"
host=xxmt2.ludork.com
port=7790

# Use the same unprivileged static server and Node installation as XXMT1.
# The copy gets its own environment, port and document root.
template="$HOME/.local/bin/xxmt1-serve.mjs"
node=$(systemctl --user cat xxmt1.service | awk -F'[= ]+' '/^ExecStart=/{print $2}')
[[ $node == /*/node && -x $node ]] || fail 'Cannot find the Node executable used by xxmt1.service.'
if [[ ! -f $template ]] || ! grep -Fq XXMT1_ROOT "$template" || ! grep -Fq XXMT1_PORT "$template"; then
    fail 'Check the XXMT1 static server template before installing.'
fi
for tool in /usr/bin/rrsync /usr/bin/rsync /usr/sbin/nginx /usr/bin/certbot; do
    [[ -x $tool ]] || fail "Missing $tool"
done
[[ $(loginctl show-user "$USER" -p Linger --value) == yes ]] || fail 'Enable lingering for ludork with sudo loginctl enable-linger ludork.'
[[ ! -L $site && ! -L $server && ! -L $unit && ! -L $available ]] || fail 'Unexpected symlink at an XXMT2 destination.'
if [[ -e $enabled || -L $enabled ]]; then
    [[ -L $enabled && $(readlink -f "$enabled") == "$available" ]] || fail "Check $enabled first."
fi
if [[ -e $available ]]; then
    # Retain the HTTPS settings added by Certbot on subsequent runs.
    if ! grep -Fq "server_name $host;" "$available" || ! grep -Fq "proxy_pass http://127.0.0.1:$port;" "$available"; then
        fail "Unexpected site in $available"
    fi
fi
if ! systemctl --user is-active --quiet xxmt2.service && [[ -n $(ss -H -lnt "sport = :$port") ]]; then
    fail "Port $port is already in use."
fi
if [[ $1 == --check ]]; then
    printf 'Ready for %s on 127.0.0.1:%s, serving %s. No changes made.\n' "$host" "$port" "$site"
    exit 0
fi

[[ -f $1 && $1 == *.pub ]] || fail 'Pass the dedicated Ed25519 public key (.pub).'
read -r kind key _ < "$1"
[[ $kind == ssh-ed25519 && $key =~ ^[A-Za-z0-9+/=]+$ ]] || fail 'Expected an Ed25519 public key.'
printf '%s %s\n' "$kind" "$key" | ssh-keygen -lf - >/dev/null
entry="restrict,command=\"/usr/bin/rrsync -wo -no-del -munge $site\" $kind $key xxmt2-webgl"
if [[ -f $keyfile ]] && grep -Fq "$key" "$keyfile" && ! grep -Fxq "$entry" "$keyfile"; then
    fail 'That public key already has different permissions. Generate a dedicated XXMT2 key.'
fi

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
mkdir -p "$site" "$(dirname "$unit")"
# Some rrsync versions require the receiver's partial directory to exist.
# Preserve it even after rsync cleans up a completed transfer.
[[ ! -L $site/.rsync-partial ]] || fail 'Unexpected symlink at .rsync-partial'
mkdir -p "$site/.rsync-partial"
chmod 0700 "$site/.rsync-partial"
touch "$site/.rsync-partial/.keep"
sed -e 's/XXMT1/XXMT2/g' -e 's/xxmt1/xxmt2/g' -e "s/7788/$port/g" "$template" > "$work/server.mjs"
"$node" --check "$work/server.mjs"
cat > "$work/xxmt2.service" <<EOF
[Unit]
Description=XXMT2 WebGL static site
After=network.target

[Service]
WorkingDirectory=$site
Environment=XXMT2_ROOT=$site
Environment=XXMT2_HOST=127.0.0.1
Environment=XXMT2_PORT=$port
ExecStart=$node $server
Restart=on-failure
RestartSec=3
NoNewPrivileges=yes

[Install]
WantedBy=default.target
EOF
install -m 0644 "$work/server.mjs" "$server"
install -m 0644 "$work/xxmt2.service" "$unit"
systemctl --user daemon-reload
systemctl --user enable xxmt2.service
systemctl --user restart xxmt2.service
# An empty site returns 404 until the first release uploads index.html.
curl --retry 5 --retry-connrefused --silent --show-error --output /dev/null "http://127.0.0.1:$port/"

if [[ ! -e $available ]]; then
    cat > "$work/xxmt2.nginx" <<EOF
server {
    listen 80;
    server_name $host;
    location ~ /\.(?!well-known/) { return 404; }
    location / {
        proxy_pass http://127.0.0.1:$port;
        proxy_http_version 1.1;
        proxy_set_header Host \$host;
        proxy_set_header X-Forwarded-Proto \$scheme;
        proxy_read_timeout 3600s;
        proxy_buffering off;
    }
}
EOF
    sudo install -m 0644 "$work/xxmt2.nginx" "$available"
fi
created=0
if [[ ! -L $enabled ]]; then
    sudo ln -s "$available" "$enabled"
    created=1
fi
if ! sudo nginx -t; then
    if (( created )); then sudo unlink "$enabled"; fi
    fail 'Nginx configuration check failed. The running configuration was not reloaded.'
fi
sudo systemctl reload nginx

umask 077
mkdir -p "$HOME/.ssh"
touch "$keyfile"
if ! grep -Fxq "$entry" "$keyfile"; then
    printf '\n%s\n' "$entry" >> "$keyfile"
fi
printf 'WEBGL_SSH_TARGET=ludork@%s:./\n' "$host"
awk -v host="$host" '{ print "WEBGL_KNOWN_HOSTS=" host " " $1 " " $2 }' /etc/ssh/ssh_host_ed25519_key.pub
if ! grep -q 'ssl_certificate ' "$available"; then
    printf 'After DNS resolves, run sudo certbot --nginx --redirect -d %s\n' "$host"
fi
