$SERVER_IP = "49.235.161.106"
$SSH_USER = "root"
$PORT = "10011"
$REMOTE_BASE = "/opt/blog_$PORT"

Write-Host "=== 停止博客服务 (端口: $PORT) ===" -ForegroundColor Cyan

ssh $SSH_USER@$SERVER_IP @"
    PID=\$(lsof -t -i:$PORT 2>/dev/null || netstat -tlnp 2>/dev/null | grep :$PORT | awk '{print \$7}' | cut -d'/' -f1)
    if [ -n "\$PID" ]; then
        echo "停止进程 PID: \$PID"
        kill -9 \$PID 2>/dev/null || true
        sleep 2
        echo "服务已停止"
    else
        echo "没有运行中的进程"
    fi
    
    echo "当前端口状态:"
    netstat -tlnp | grep :$PORT || ss -tlnp | grep :$PORT || echo "端口 $PORT 未被占用"
"@
