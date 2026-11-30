#!/usr/bin/env bash

# ============================================================
# Eco-Salud - Controlador de desarrollo
# Backend: Flask  -> 3001
# Frontend: Vite -> 3000
# Database: SQLite -> dev.db
# ============================================================

set -u

# ------------------------------------------------------------
# 1. Resolver la raíz del proyecto
# ------------------------------------------------------------

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
RUNTIME_DIR="$PROJECT_DIR/.dev-runtime"

BACKEND_PID_FILE="$RUNTIME_DIR/backend.pid"
FRONTEND_PID_FILE="$RUNTIME_DIR/frontend.pid"

BACKEND_LOG="$RUNTIME_DIR/backend.log"
FRONTEND_LOG="$RUNTIME_DIR/frontend.log"

BACKEND_PORT=3001
FRONTEND_PORT=3000

# ------------------------------------------------------------
# 2. Preparar directorio de ejecución
# ------------------------------------------------------------

mkdir -p "$RUNTIME_DIR"

# ------------------------------------------------------------
# 3. Verificar que un proceso pertenece a este proyecto
# ------------------------------------------------------------

is_project_process() {
    local pid="$1"
    local type="$2"
    local process_dir
    local command_line

    [[ -d "/proc/$pid" ]] || return 1

    process_dir="$(readlink -f "/proc/$pid/cwd" 2>/dev/null || true)"
    command_line="$(tr '\0' ' ' < "/proc/$pid/cmdline" 2>/dev/null || true)"

    [[ "$process_dir" == "$PROJECT_DIR" ]] || return 1

    case "$type" in
        backend)
            [[ "$command_line" == *flask* ]] || return 1
            ;;
        frontend)
            [[ "$command_line" == *vite* ]] || return 1
            ;;
        *)
            return 1
            ;;
    esac

    return 0
}

# ------------------------------------------------------------
# 4. Verificar estado de un servicio
# ------------------------------------------------------------

service_status() {
    local name="$1"
    local pid_file="$2"
    local type="$3"

    if [[ ! -f "$pid_file" ]]; then
        echo "$name: detenido"
        return
    fi

    local pid
    pid="$(cat "$pid_file")"

    if is_project_process "$pid" "$type"; then
        echo "$name: ejecutándose (PID $pid)"
    else
        echo "$name: detenido o PID obsoleto"
    fi
}

# ------------------------------------------------------------
# 5. Iniciar Backend
# ------------------------------------------------------------

start_backend() {
    echo "Iniciando Backend Flask..."

    if [[ ! -x "$PROJECT_DIR/.venv/bin/python" ]]; then
        echo "ERROR: No se encontró Python del entorno virtual."
        return 1
    fi

    if [[ -f "$BACKEND_PID_FILE" ]]; then
        local old_pid
        old_pid="$(cat "$BACKEND_PID_FILE")"

        if is_project_process "$old_pid" backend; then
            echo "Backend ya está ejecutándose (PID $old_pid)."
            return 0
        else
            rm -f "$BACKEND_PID_FILE"
        fi
    fi

    if command -v ss >/dev/null 2>&1 &&
       ss -ltn | awk '$4 ~ /:3001$/ {found=1} END {exit !found}'; then
        echo "ERROR: El puerto 3001 ya está ocupado."
        echo "No se detuvo ningún proceso externo."
        return 1
    fi

    cd "$PROJECT_DIR" || return 1

    FLASK_DEBUG=1 \
    FORCE_SQLITE=1 \
    FLASK_APP=src/app.py \
    PORT=3001 \
    AUTO_CREATE_SCHEMA=0 \
    MIGRATE_ON_START=0 \
    "$PROJECT_DIR/.venv/bin/python" -m flask run \
        --host 127.0.0.1 \
        --port 3001 \
        --no-reload \
        >> "$BACKEND_LOG" 2>&1 &

    local pid=$!
    echo "$pid" > "$BACKEND_PID_FILE"

    sleep 2

    if is_project_process "$pid" backend; then
        echo "Backend iniciado correctamente."
        echo "URL: http://localhost:3001"
        echo "PID: $pid"
    else
        echo "ERROR: El Backend no pudo iniciarse."
        rm -f "$BACKEND_PID_FILE"
        echo "Revisa los logs con: ./dev.sh logs"
        return 1
    fi
}

# ------------------------------------------------------------
# 6. Iniciar Frontend
# ------------------------------------------------------------

start_frontend() {
    echo "Iniciando Frontend Vite..."

    if [[ ! -x "$PROJECT_DIR/node_modules/.bin/vite" ]]; then
        echo "ERROR: Vite no está instalado en node_modules."
        return 1
    fi

    if [[ -f "$FRONTEND_PID_FILE" ]]; then
        local old_pid
        old_pid="$(cat "$FRONTEND_PID_FILE")"

        if is_project_process "$old_pid" frontend; then
            echo "Frontend ya está ejecutándose (PID $old_pid)."
            return 0
        else
            rm -f "$FRONTEND_PID_FILE"
        fi
    fi

    if command -v ss >/dev/null 2>&1 &&
       ss -ltn | awk '$4 ~ /:3000$/ {found=1} END {exit !found}'; then
        echo "ERROR: El puerto 3000 ya está ocupado."
        echo "No se detuvo ningún proceso externo."
        return 1
    fi

    cd "$PROJECT_DIR" || return 1

    "$PROJECT_DIR/node_modules/.bin/vite" \
        --host 127.0.0.1 \
        --port 3000 \
        >> "$FRONTEND_LOG" 2>&1 &

    local pid=$!
    echo "$pid" > "$FRONTEND_PID_FILE"

    sleep 2

    if is_project_process "$pid" frontend; then
        echo "Frontend iniciado correctamente."
        echo "URL: http://localhost:3000"
        echo "PID: $pid"
    else
        echo "ERROR: El Frontend no pudo iniciarse."
        rm -f "$FRONTEND_PID_FILE"
        echo "Revisa los logs con: ./dev.sh logs"
        return 1
    fi
}

# ------------------------------------------------------------
# 7. Detener un servicio de forma segura
# ------------------------------------------------------------

stop_service() {
    local name="$1"
    local pid_file="$2"
    local type="$3"

    if [[ ! -f "$pid_file" ]]; then
        echo "$name no está registrado como ejecutándose."
        return 0
    fi

    local pid
    pid="$(cat "$pid_file")"

    if ! is_project_process "$pid" "$type"; then
        echo "$name: PID obsoleto o proceso ajeno."
        rm -f "$pid_file"
        return 0
    fi

    echo "Deteniendo $name (PID $pid)..."

    kill -TERM "$pid" 2>/dev/null || true

    local attempts=0

    while kill -0 "$pid" 2>/dev/null && [[ $attempts -lt 10 ]]; do
        sleep 1
        attempts=$((attempts + 1))
    done

    if kill -0 "$pid" 2>/dev/null; then
        echo "ERROR: $name no terminó después de 10 segundos."
        echo "No se enviará una señal de fuerza automáticamente."
        return 1
    fi

    rm -f "$pid_file"

    echo "$name detenido."
}

# ------------------------------------------------------------
# 8. Iniciar ambos servicios
# ------------------------------------------------------------

start_all() {
    echo ""
    echo "======================================"
    echo "       INICIANDO ECO-SALUD"
    echo "======================================"
    echo ""

    start_backend || return 1

    start_frontend || {
        echo "No se pudo iniciar Frontend."
        echo "Deteniendo Backend iniciado en esta sesión..."
        stop_service "Backend" "$BACKEND_PID_FILE" backend
        return 1
    }

    echo ""
    echo "======================================"
    echo " ECO-SALUD ESTÁ LISTO"
    echo "======================================"
    echo ""
    echo "Frontend: http://localhost:3000"
    echo "Backend:  http://localhost:3001"
    echo ""
}

# ------------------------------------------------------------
# 9. Detener ambos servicios
# ------------------------------------------------------------

stop_all() {
    echo ""
    echo "Deteniendo Eco-Salud..."
    echo ""

    stop_service "Frontend" "$FRONTEND_PID_FILE" frontend
    stop_service "Backend" "$BACKEND_PID_FILE" backend

    echo ""
    echo "Proceso de detención finalizado."
}

# ------------------------------------------------------------
# 10. Mostrar estado
# ------------------------------------------------------------

show_status() {
    echo ""
    echo "======================================"
    echo "        ESTADO DE ECO-SALUD"
    echo "======================================"
    echo ""

    service_status "Backend Flask" "$BACKEND_PID_FILE" backend
    service_status "Frontend Vite" "$FRONTEND_PID_FILE" frontend

    echo ""
    echo "URLs:"
    echo "Frontend: http://localhost:3000"
    echo "Backend:  http://localhost:3001"
    echo ""
}

# ------------------------------------------------------------
# 11. Mostrar logs
# ------------------------------------------------------------

show_logs() {
    echo ""
    echo "======================================"
    echo "         LOGS DE ECO-SALUD"
    echo "======================================"
    echo ""

    if [[ -f "$BACKEND_LOG" ]]; then
        echo "========== BACKEND =========="
        tail -n 50 "$BACKEND_LOG"
    else
        echo "Backend: todavía no existen logs."
    fi

    echo ""

    if [[ -f "$FRONTEND_LOG" ]]; then
        echo "========== FRONTEND =========="
        tail -n 50 "$FRONTEND_LOG"
    else
        echo "Frontend: todavía no existen logs."
    fi
}

# ------------------------------------------------------------
# 12. Reiniciar servicios
# ------------------------------------------------------------

restart_all() {
    stop_all
    sleep 1
    start_all
}

# ------------------------------------------------------------
# 13. Menú de comandos
# ------------------------------------------------------------

case "${1:-}" in
    start)
        start_all
        ;;
    stop)
        stop_all
        ;;
    restart)
        restart_all
        ;;
    status)
        show_status
        ;;
    logs)
        show_logs
        ;;
    *)
        echo ""
        echo "Uso: ./dev.sh {start|stop|restart|status|logs}"
        echo ""
        echo "Comandos disponibles:"
        echo "  start    Iniciar Backend y Frontend"
        echo "  stop     Detener ambos servicios"
        echo "  restart  Reiniciar ambos servicios"
        echo "  status   Mostrar estado"
        echo "  logs     Mostrar logs recientes"
        echo ""
        exit 1
        ;;
esac
