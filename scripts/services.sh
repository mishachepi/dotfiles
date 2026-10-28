#!/usr/bin/env bash
# services — show every service running on this machine, in one screen.
#
# macOS: launchd user agents + system daemons (third-party; -a adds Apple's),
#        brew services, containers (docker / Apple container), listening ports.
# Linux: systemd system + user units, containers, listening ports.
#
# Usage: services.sh [-a] [-h]
#   -a  include Apple/system services (com.apple.*) on macOS
# Run with sudo to see ports and daemons owned by other users.

set -uo pipefail

ALL=false
case "${1:-}" in
  -a) ALL=true ;;
  -h|--help) sed -n '2,11p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
  "") ;;
  *) echo "unknown option: $1 (see -h)" >&2; exit 2 ;;
esac

B='\033[1m'; G='\033[0;32m'; R='\033[0;31m'; D='\033[2m'; N='\033[0m'
hr() { printf "\n${B}== %s ==${N}\n" "$1"; }
has() { command -v "$1" >/dev/null 2>&1; }
# run with a time limit: some CLIs (apple `container`, docker) hang when their daemon is down
t() { local sec=$1; shift; perl -e 'alarm shift; exec @ARGV' "$sec" "$@"; }

# label filter: hide Apple's own services unless -a
keep() { $ALL || [[ "$1" != com.apple.* ]]; }

launchd_user() {
  hr "launchd: user agents (gui/$(id -u))"
  local disabled
  disabled=$(launchctl print-disabled "gui/$(id -u)" 2>/dev/null | awk -F'"' '/=> disabled/{print $2}')
  printf "${D}%-8s %-6s %s${N}\n" PID EXIT LABEL
  launchctl list | tail -n +2 | sort -k3 | while read -r pid status label; do
    keep "$label" || continue
    if [[ "$pid" != "-" ]]; then c=$G; elif [[ "$status" != "0" ]]; then c=$R; else c=$D; fi
    printf "${c}%-8s %-6s %s${N}\n" "$pid" "$status" "$label"
  done
  # plists on disk that launchd will not load
  for f in "$HOME"/Library/LaunchAgents/*.plist; do
    [[ -e "$f" ]] || continue
    l=$(basename "$f" .plist)
    grep -qx "$l" <<<"$disabled" && printf "${R}%-8s %-6s %s  (disabled)${N}\n" - - "$l"
  done
}

launchd_system() {
  hr "launchd: system daemons (/Library/LaunchDaemons$($ALL && echo ', /System'))"
  printf "${D}%-8s %-12s %s${N}\n" PID STATE LABEL
  local dirs=(/Library/LaunchDaemons)
  $ALL && dirs+=(/System/Library/LaunchDaemons)
  for d in "${dirs[@]}"; do
    for f in "$d"/*.plist; do
      [[ -e "$f" ]] || continue
      l=$(/usr/libexec/PlistBuddy -c 'Print :Label' "$f" 2>/dev/null || basename "$f" .plist)
      info=$(launchctl print "system/$l" 2>/dev/null)
      if [[ -z "$info" ]]; then printf "${D}%-8s %-12s %s${N}\n" - "not loaded" "$l"; continue; fi
      pid=$(awk '/^\tpid = /{print $3; exit}' <<<"$info")
      st=$(awk '/^\tstate = /{sub(/^\tstate = /,""); print; exit}' <<<"$info")
      [[ -n "$pid" ]] && c=$G || c=$D
      printf "${c}%-8s %-12s %s${N}\n" "${pid:--}" "${st:-?}" "$l"
    done
  done
}

brew_services() {
  has brew || return 0
  hr "brew services"
  t 20 brew services list 2>/dev/null
}

systemd_units() {
  has systemctl || return 0
  hr "systemd: system services (running)"
  systemctl list-units --type=service --state=running --no-legend --no-pager 2>/dev/null | awk '{print $1}'
  hr "systemd: failed units"
  systemctl list-units --state=failed --no-legend --no-pager 2>/dev/null | awk '{print $1}'
  hr "systemd: user services (running)"
  systemctl --user list-units --type=service --state=running --no-legend --no-pager 2>/dev/null | awk '{print $1}'
}

containers() {
  if has docker && t 5 docker info >/dev/null 2>&1; then
    hr "docker containers"
    t 10 docker ps --format 'table {{.Names}}\t{{.Image}}\t{{.Status}}\t{{.Ports}}'
  fi
  if has container && t 5 container list >/dev/null 2>&1; then
    hr "apple containers"
    t 10 container list
  fi
  if has podman && t 5 podman info >/dev/null 2>&1; then
    hr "podman containers"
    t 10 podman ps --format 'table {{.Names}}\t{{.Image}}\t{{.Status}}\t{{.Ports}}'
  fi
}

ports() {
  hr "listening TCP ports"
  if has lsof; then
    lsof -nP -iTCP -sTCP:LISTEN 2>/dev/null \
      | awk 'NR>1{split($9,a,":"); print a[length(a)] "\t" $1 "\t" $2 "\t" $9}' \
      | sort -n -u | awk 'BEGIN{printf "PORT\tCOMMAND\tPID\tADDRESS\n"}{print}' | column -t -s $'\t'
  elif has ss; then
    ss -tlnp
  fi
}

case "$(uname -s)" in
  Darwin) launchd_user; launchd_system; brew_services ;;
  Linux)  systemd_units ;;
esac
containers
ports
