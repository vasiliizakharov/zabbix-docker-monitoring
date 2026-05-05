#!/usr/bin/env bash
# Idempotent installer for zabbix-docker-monitoring.
# Author: Vasilii Zakharov <vasiliiazakharov@gmail.com>

set -euo pipefail

if ! id zabbix >/dev/null 2>&1; then
  echo "ERROR: user 'zabbix' not found." >&2
  exit 1
fi

CONF_DIR=/etc/zabbix/zabbix_agentd.d
SCRIPT_DIR=/usr/local/bin
SELF=$(cd "$(dirname "$0")" && pwd)

install -d -m 0755 "$CONF_DIR"
install -m 0644 "$SELF/userparameter_docker.conf" -t "$CONF_DIR/"
install -m 0755 "$SELF/scripts/zbx_docker.sh" -t "$SCRIPT_DIR/"

if getent group docker >/dev/null && ! id -nG zabbix | tr ' ' '\n' | grep -qx docker; then
  cat <<'WARN' >&2
NOTE: zabbix user is not in the 'docker' group. Choose one:
  sudo usermod -aG docker zabbix
or run a read-only docker-socket-proxy and point DOCKER_HOST at it.
WARN
fi

if systemctl restart zabbix-agent2 2>/dev/null; then
  echo "Restarted zabbix-agent2"
elif systemctl restart zabbix-agent 2>/dev/null; then
  echo "Restarted zabbix-agent"
fi

echo "Installed."
