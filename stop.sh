#!/usr/bin/env bash
#
# stop.sh — todoapp-vue-spring 로컬 실행 종료
#   포트(8081/5176)를 점유한 프로세스와 start.sh가 기록한 부모 프로세스를 종료.
#
set -uo pipefail

BACKEND_PORT="${BACKEND_PORT:-8081}"
FRONTEND_PORT="${FRONTEND_PORT:-5176}"
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
RUN_DIR="$ROOT_DIR/.run"
PID_FILE="$RUN_DIR/pids"

c_ok()   { printf '  \033[32m✔\033[0m %s\n' "$1"; }
c_info() { printf '  · %s\n' "$1"; }

# 특정 포트의 리스너를 찾아 종료 (mvn→java 등 자식까지 처리)
stop_port() {
  local port="$1" label="$2" pids
  pids="$(lsof -ti tcp:"$port" -sTCP:LISTEN 2>/dev/null || true)"
  if [ -z "$pids" ]; then
    printf '  · %s :%s — 실행 중 아님\n' "$label" "$port"
    return
  fi
  kill $pids 2>/dev/null || true
  for _ in $(seq 1 10); do
    sleep 1
    lsof -ti tcp:"$port" -sTCP:LISTEN >/dev/null 2>&1 || break
  done
  # 아직 살아있으면 강제 종료
  if lsof -ti tcp:"$port" -sTCP:LISTEN >/dev/null 2>&1; then
    c_info "$label 강제 종료(SIGKILL)"
    kill -9 $pids 2>/dev/null || true
  fi
  c_ok "$label :$port 종료됨"
}

printf '\n\033[1m▶ todoapp-vue-spring 종료\033[0m\n'
stop_port "$FRONTEND_PORT" "frontend"
stop_port "$BACKEND_PORT"  "backend"

# start.sh가 기록한 부모 프로세스(mvn / npm) 정리
if [ -f "$PID_FILE" ]; then
  while read -r p; do
    [ -n "$p" ] && kill "$p" 2>/dev/null || true
  done < "$PID_FILE"
  rm -f "$PID_FILE"
fi

printf '\n  모두 종료됨.\n'
