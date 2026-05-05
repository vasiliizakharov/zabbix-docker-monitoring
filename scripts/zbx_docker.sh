#!/usr/bin/env bash
# Docker metrics for Zabbix.
# Usage:
#   zbx_docker.sh discovery
#   zbx_docker.sh count {running|exited|paused|total}
#   zbx_docker.sh state <container>
#   zbx_docker.sh restarts <container>
#   zbx_docker.sh health <container>
#   zbx_docker.sh images_count
#   zbx_docker.sh volumes_count
# Author: Vasilii Zakharov <vasiliiazakharov@gmail.com>

set -euo pipefail

mode="${1:-}"
arg="${2:-}"

discovery() {
  local first=1
  printf '{"data":['
  while IFS=$'\t' read -r name image; do
    [[ -z "$name" ]] && continue
    if [[ $first -eq 1 ]]; then first=0; else printf ','; fi
    printf '{"{#NAME}":"%s","{#IMAGE}":"%s"}' "$name" "$image"
  done < <(docker ps -a --format '{{.Names}}\t{{.Image}}' 2>/dev/null)
  printf ']}\n'
}

count() {
  case "${arg:-total}" in
    running) docker ps -q --filter status=running 2>/dev/null | wc -l ;;
    exited)  docker ps -aq --filter status=exited 2>/dev/null | wc -l ;;
    paused)  docker ps -aq --filter status=paused 2>/dev/null | wc -l ;;
    total)   docker ps -aq 2>/dev/null | wc -l ;;
    *) echo 0 ;;
  esac
}

state() {
  docker inspect -f '{{.State.Status}}' "$arg" 2>/dev/null || echo "missing"
}

restarts() {
  docker inspect -f '{{.RestartCount}}' "$arg" 2>/dev/null || echo 0
}

health() {
  # No healthcheck -> "none". Has healthcheck -> healthy|unhealthy|starting.
  docker inspect -f '{{if .State.Health}}{{.State.Health.Status}}{{else}}none{{end}}' "$arg" 2>/dev/null \
    || echo "none"
}

images_count() {
  docker images -q 2>/dev/null | sort -u | wc -l
}

volumes_count() {
  docker volume ls -q 2>/dev/null | wc -l
}

case "$mode" in
  discovery)     discovery ;;
  count)         count ;;
  state)         state ;;
  restarts)      restarts ;;
  health)        health ;;
  images_count)  images_count ;;
  volumes_count) volumes_count ;;
  *) echo "usage: $0 {discovery|count|state|restarts|health|images_count|volumes_count} [arg]" >&2; exit 2 ;;
esac
