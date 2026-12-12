#!/usr/bin/env bash
#
# start.sh — todoapp-vue-spring 로컬 실행
#   백엔드(Spring Boot) :8081  /  프론트엔드(Vite) :5176
#
# 사용:  ./start.sh
#   포트 변경: BACKEND_PORT=9000 FRONTEND_PORT=5180 ./start.sh
#
set -euo pipefail

BACKEND_PORT="${BACKEND_PORT:-8081}"
FRONTEND_PORT="${FRONTEND_PORT:-5176}"
DB_CONTAINER="${DB_CONTAINER:-todoapp-postgres}"

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKEND_DIR="$ROOT_DIR/backend"
FRONTEND_DIR="$ROOT_DIR/frontend"
RUN_DIR="$ROOT_DIR/.run"
mkdir -p "$RUN_DIR"
: > "$RUN_DIR/pids"        # PID 기록 초기화

BACKEND_LOG="$RUN_DIR/backend.log"
FRONTEND_LOG="$RUN_DIR/frontend.log"

# ---------- 출력 헬퍼 ----------
hdr()    { printf '\n\033[1m▶ %s\033[0m\n' "$1"; }
c_ok()   { printf '  \033[32m✔\033[0m %s\n' "$1"; }
c_warn() { printf '  \033[33m!\033[0m %s\n' "$1"; }
c_err()  { printf '  \033[31m✘\033[0m %s\n' "$1"; }
spin()   { printf '  · %s' "$1"; }

port_taken() { lsof -iTCP:"$1" -sTCP:LISTEN -P -n >/dev/null 2>&1; }

# ---------- JDK 17 탐색 (빈 문자열 = PATH의 java 사용) ----------
resolve_java_home() {
  if [ -n "${JAVA_HOME:-}" ] && [ -x "$JAVA_HOME/bin/java" ]; then echo "$JAVA_HOME"; return; fi
  for c in /opt/homebrew/opt/openjdk@17 /usr/local/opt/openjdk@17; do
    [ -x "$c/bin/java" ] && { echo "$c"; return; }
  done
  if command -v /usr/libexec/java_home >/dev/null 2>&1; then
    local jh; jh="$(/usr/libexec/java_home -v 17 2>/dev/null || true)"
    [ -n "$jh" ] && [ -x "$jh/bin/java" ] && { echo "$jh"; return; }
  fi
  if command -v java >/dev/null 2>&1; then echo; return; fi
  return 1
}

hdr "todoapp-vue-spring 시작 (backend :$BACKEND_PORT / frontend :$FRONTEND_PORT)"

# ---------- DB 컨테이너 확인 ----------
if command -v docker >/dev/null 2>&1; then
  if docker ps -a --format '{{.Names}}' 2>/dev/null | grep -qx "$DB_CONTAINER"; then
    if docker inspect -f '{{.State.Running}}' "$DB_CONTAINER" 2>/dev/null | grep -q true; then
      c_ok "DB 컨테이너 실행 중 ($DB_CONTAINER)"
    else
      docker start "$DB_CONTAINER" >/dev/null
      c_ok "DB 컨테이너 시작됨 ($DB_CONTAINER)"
    fi
  else
    c_warn "DB 컨테이너 '$DB_CONTAINER' 없음 — PostgreSQL(5432)을 직접 띄워주세요"
  fi
else
  c_warn "docker 없음 — DB(5432) 수동 확인 필요"
fi

# ---------- 백엔드 ----------
if port_taken "$BACKEND_PORT"; then
  c_warn "백엔드 :$BACKEND_PORT 이미 실행 중 — 건너뜀"
else
  JH="$(resolve_java_home || true)"
  if [ -z "${JH:-}" ] && ! command -v java >/dev/null 2>&1; then
    c_err "JDK 17을 찾을 수 없음 — JAVA_HOME 지정 또는 'brew install openjdk@17' 필요"
    exit 1
  fi
  spin "백엔드 부팅 중..."
  (
    [ -n "${JH:-}" ] && { export JAVA_HOME="$JH"; export PATH="$JH/bin:$PATH"; }
    cd "$BACKEND_DIR"
    mvn -q spring-boot:run
  ) >"$BACKEND_LOG" 2>&1 &
  echo $! >>"$RUN_DIR/pids"
  ok=0
  for _ in $(seq 1 120); do
    if curl -sf -m 2 "http://localhost:$BACKEND_PORT/actuator/health" >/dev/null 2>&1; then ok=1; break; fi
    if grep -qE 'APPLICATION FAILED TO START|BUILD FAILURE|Web server failed to start' "$BACKEND_LOG" 2>/dev/null; then
      printf ' 실패\n'; c_err "백엔드 시작 실패 — 로그: $BACKEND_LOG"; tail -25 "$BACKEND_LOG" >&2; exit 1
    fi
    sleep 2
  done
  if [ "$ok" = 1 ]; then printf ' 준비완료\n'; c_ok "백엔드 :$BACKEND_PORT  (log: $BACKEND_LOG)"
  else printf ' 시간초과\n'; c_warn "백엔드 준비 확인 안됨 — 로그 확인: $BACKEND_LOG"; fi
fi

# ---------- 프론트엔드 ----------
if port_taken "$FRONTEND_PORT"; then
  c_warn "프론트엔드 :$FRONTEND_PORT 이미 실행 중 — 건너뜀"
else
  spin "프론트엔드 부팅 중..."
  (
    cd "$FRONTEND_DIR"
    npm run dev -- --port "$FRONTEND_PORT"
  ) >"$FRONTEND_LOG" 2>&1 &
  echo $! >>"$RUN_DIR/pids"
  ok=0
  for _ in $(seq 1 40); do
    if curl -sf -m 2 "http://localhost:$FRONTEND_PORT/" >/dev/null 2>&1; then ok=1; break; fi
    if grep -qE 'EADDRINUSE|Port is already in use' "$FRONTEND_LOG" 2>/dev/null; then
      printf ' 실패(포트사용중)\n'; c_err "프론트엔드 포트 충돌 — 로그: $FRONTEND_LOG"; exit 1
    fi
    sleep 1
  done
  if [ "$ok" = 1 ]; then printf ' 준비완료\n'; c_ok "프론트엔드 :$FRONTEND_PORT  (log: $FRONTEND_LOG)"
  else printf ' 시간초과\n'; c_warn "프론트엔드 준비 확인 안됨 — 로그 확인: $FRONTEND_LOG"; fi
fi

# ---------- 요약 ----------
hdr "접속"
printf '  앱:     http://localhost:%s\n' "$FRONTEND_PORT"
printf '  API:    http://localhost:%s/api/todos\n' "$BACKEND_PORT"
printf '  health: http://localhost:%s/actuator/health\n' "$BACKEND_PORT"
printf '\n  종료: ./stop.sh   (로그: %s/)\n' "$RUN_DIR"
