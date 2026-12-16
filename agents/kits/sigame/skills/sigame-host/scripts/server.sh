#!/bin/bash
# Local SIGame server: status | start | recreate
# start: colima + container (recreates it if the Mac's LAN IP changed); prints the room-creation URL.
set -euo pipefail
cmd=${1:-status}
ip=$(ipconfig getifaddr en0 || ipconfig getifaddr en1)
url="http://$ip:5080"

current_url() { docker inspect sigame --format '{{range .Config.Env}}{{println .}}{{end}}' 2>/dev/null | sed -n 's/^PublicUrl=//p'; }

run() {
  docker rm -f sigame >/dev/null 2>&1 || true
  docker run -d --name sigame --restart unless-stopped \
    -p 0.0.0.0:5080:8080 -e PublicUrl="$url" \
    --read-only --cap-drop ALL --security-opt no-new-privileges:true \
    --tmpfs /tmp:rw,noexec,nosuid,size=128m \
    --health-cmd "curl --fail --silent --show-error http://127.0.0.1:8080/health || exit 1" \
    --health-interval 15s --health-timeout 5s --health-start-period 20s --health-retries 3 \
    sigame-selfhost:local >/dev/null
}

case $cmd in
  status)
    colima status 2>&1 | head -1
    docker ps -a --filter name=sigame --format '{{.Names}} {{.Status}}' || true
    echo "PublicUrl=$(current_url) LAN=$url"
    curl -s --max-time 3 "$url/health" && echo ;;
  start)
    colima status >/dev/null 2>&1 || colima start --cpu 4 --memory 5 --disk 20
    if [ "$(current_url)" != "$url" ]; then run; else docker start sigame >/dev/null; fi
    for _ in $(seq 30); do curl -sf --max-time 2 "$url/health" >/dev/null && break; sleep 1; done
    curl -s --max-time 3 "$url/health"; echo
    echo "Open: $url/" ;;
  recreate)
    run; echo "Recreated with PublicUrl=$url (all rooms and uploaded packs are gone)" ;;
  *) echo "usage: server.sh status|start|recreate"; exit 2 ;;
esac
