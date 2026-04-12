$SERVER_IP = "49.235.161.106"
$SSH_USER = "root"
$PORT = "10011"
$REMOTE_BASE = "/opt/blog_$PORT"

Write-Host "=== 查看博客服务日志 (端口: $PORT) ===" -ForegroundColor Cyan

ssh $SSH_USER@$SERVER_IP "tail -100 -f $REMOTE_BASE/logs/blog_$PORT.log"
