#!/bin/bash
# 博客项目管理脚本 - 端口 10013

PORT=10013
REMOTE_DIR="/opt/blog-${PORT}"
JAR_NAME="blog-1.0.0.jar"
LOG_FILE="${REMOTE_DIR}/logs/app.log"
PID_FILE="${REMOTE_DIR}/app.pid"

# 检查进程是否运行
check_status() {
    if [ -f "$PID_FILE" ]; then
        PID=$(cat "$PID_FILE")
        if ps -p "$PID" > /dev/null 2>&1; then
            echo "运行中 (PID: $PID)"
            return 0
        fi
    fi
    # 尝试通过进程名查找
    PID=$(pgrep -f "java.*${JAR_NAME}.*${PORT}")
    if [ -n "$PID" ]; then
        echo "$PID" > "$PID_FILE"
        echo "运行中 (PID: $PID)"
        return 0
    fi
    echo "未运行"
    return 1
}

# 启动服务
start() {
    echo "启动博客服务 (端口 ${PORT})..."
    if check_status | grep -q "运行中"; then
        echo "服务已经在运行！"
        exit 1
    fi
    
    mkdir -p "${REMOTE_DIR}/logs"
    cd "${REMOTE_DIR}" || exit 1
    
    # 关闭占用端口的其他进程
    echo "检查并关闭占用端口 ${PORT} 的进程..."
    fuser -k "${PORT}/tcp" 2>/dev/null || true
    
    # 启动服务
    nohup java -jar "${JAR_NAME}" --server.port="${PORT}" > "${LOG_FILE}" 2>&1 &
    PID=$!
    echo $PID > "$PID_FILE"
    
    # 等待启动
    sleep 3
    
    if ps -p "$PID" > /dev/null 2>&1; then
        echo "启动成功！PID: $PID"
        echo "日志: tail -f ${LOG_FILE}"
    else
        echo "启动失败！查看日志:"
        tail -n 20 "${LOG_FILE}"
        rm -f "$PID_FILE"
        exit 1
    fi
}

# 停止服务
stop() {
    echo "停止博客服务 (端口 ${PORT})..."
    
    # 从 PID 文件停止
    if [ -f "$PID_FILE" ]; then
        PID=$(cat "$PID_FILE")
        if ps -p "$PID" > /dev/null 2>&1; then
            kill "$PID"
            sleep 2
            # 强制终止
            if ps -p "$PID" > /dev/null 2>&1; then
                kill -9 "$PID" 2>/dev/null || true
            fi
            echo "已停止 (PID: $PID)"
        fi
        rm -f "$PID_FILE"
    fi
    
    # 通过进程名停止
    pkill -f "java.*${JAR_NAME}.*${PORT}" 2>/dev/null || true
    
    # 关闭占用端口的进程
    fuser -k "${PORT}/tcp" 2>/dev/null || true
    
    echo "服务已停止"
}

# 重启服务
restart() {
    stop
    sleep 2
    start
}

# 查看日志
logs() {
    if [ -f "$LOG_FILE" ]; then
        echo "=== 最近 50 行日志 ==="
        tail -n 50 "$LOG_FILE"
    else
        echo "日志文件不存在: $LOG_FILE"
    fi
}

# 实时查看日志
follow() {
    if [ -f "$LOG_FILE" ]; then
        echo "=== 实时日志 (按 Ctrl+C 退出) ==="
        tail -f "$LOG_FILE"
    else
        echo "日志文件不存在: $LOG_FILE"
    fi
}

# 查看状态
status() {
    echo -n "服务状态: "
    check_status
}

# 使用说明
usage() {
    echo "用法: $0 {start|stop|restart|status|logs|follow}"
    echo ""
    echo "命令:"
    echo "  start    - 启动服务"
    echo "  stop     - 停止服务"
    echo "  restart  - 重启服务"
    echo "  status   - 查看状态"
    echo "  logs     - 查看最近日志"
    echo "  follow   - 实时查看日志"
}

# 主逻辑
case "$1" in
    start)
        start
        ;;
    stop)
        stop
        ;;
    restart)
        restart
        ;;
    status)
        status
        ;;
    logs)
        logs
        ;;
    follow)
        follow
        ;;
    *)
        usage
        exit 1
        ;;
esac
