$SERVER_IP = "49.235.161.106"
$SSH_USER = "root"
$PORT = "10011"
$REMOTE_BASE = "/opt/blog_$PORT"

Write-Host "=== 博客项目部署脚本 (端口: $PORT) ===" -ForegroundColor Cyan

Write-Host "`n[1/8] 检查SSH连接..." -ForegroundColor Yellow
ssh $SSH_USER@$SERVER_IP "echo 'SSH连接成功'"
if ($LASTEXITCODE -ne 0) {
    Write-Host "SSH连接失败，请检查密钥配置" -ForegroundColor Red
    exit 1
}

Write-Host "`n[2/8] 创建远程目录结构..." -ForegroundColor Yellow
ssh $SSH_USER@$SERVER_IP "mkdir -p $REMOTE_BASE $REMOTE_BASE/dist $REMOTE_BASE/logs"

Write-Host "`n[3/8] 上传项目源码到服务器..." -ForegroundColor Yellow
scp -r backend $SSH_USER@$SERVER_IP:$REMOTE_BASE/
scp -r frontend $SSH_USER@$SERVER_IP:$REMOTE_BASE/

Write-Host "`n[4/8] 关闭占用 $PORT 端口的旧进程..." -ForegroundColor Yellow
ssh $SSH_USER@$SERVER_IP @"
    PID=\$(lsof -t -i:$PORT 2>/dev/null || netstat -tlnp 2>/dev/null | grep :$PORT | awk '{print \$7}' | cut -d'/' -f1)
    if [ -n \"\$PID\" ]; then
        echo \"停止旧进程 PID: \$PID\"
        kill -9 \$PID 2>/dev/null || true
        sleep 2
    else
        echo \"没有运行中的旧进程\"
    fi
"@

Write-Host "`n[5/8] 在服务器上打包后端 (SpringBoot)..." -ForegroundColor Yellow
ssh $SSH_USER@$SERVER_IP @"
    cd $REMOTE_BASE/backend
    if ! command -v mvn &> /dev/null; then
        echo \"安装Maven...\"
        yum install -y maven 2>/dev/null || apt-get install -y maven 2>/dev/null
    fi
    if ! command -v java &> /dev/null; then
        echo \"安装Java...\"
        yum install -y java-17-openjdk 2>/dev/null || apt-get install -y openjdk-17-jdk 2>/dev/null
    fi
    mvn clean package -DskipTests
    cp target/blog-*.jar $REMOTE_BASE/blog_$PORT.jar
    echo \"后端打包完成: $REMOTE_BASE/blog_$PORT.jar\"
"@

Write-Host "`n[6/8] 在服务器上打包前端 (Vue)..." -ForegroundColor Yellow
ssh $SSH_USER@$SERVER_IP @"
    cd $REMOTE_BASE/frontend
    if ! command -v node &> /dev/null; then
        echo \"安装Node.js...\"
        curl -fsSL https://rpm.nodesource.com/setup_18.x | bash - 2>/dev/null
        yum install -y nodejs 2>/dev/null || apt-get install -y nodejs npm 2>/dev/null
    fi
    npm install
    npm run build
    cp -r dist/* $REMOTE_BASE/dist/
    echo \"前端打包完成: $REMOTE_BASE/dist/\"
"@

Write-Host "`n[7/8] 配置Nginx并启动后端服务..." -ForegroundColor Yellow
ssh $SSH_USER@$SERVER_IP @"
    echo '配置Nginx...'
    cat > /etc/nginx/conf.d/blog_$PORT.conf << 'NGINXEOF'
server {
    listen 80;
    server_name $SERVER_IP;
    location /blog_$PORT/ {
        alias $REMOTE_BASE/dist/;
        index index.html;
        try_files \$uri \$uri/ /blog_$PORT/index.html;
    }
    location /blog_$PORT/api/ {
        proxy_pass http://localhost:$PORT/api/;
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
    }
}
NGINXEOF

    nginx -t && systemctl reload nginx

    echo '启动后端服务...'
    cd $REMOTE_BASE
    nohup java -jar blog_$PORT.jar --server.port=$PORT > logs/blog_$PORT.log 2>&1 &
    
    sleep 5
    echo '服务启动完成，PID:'
    ps aux | grep 'blog_$PORT.jar' | grep -v grep | awk '{print \$2}'
"@

Write-Host "`n[8/8] 验证服务状态..." -ForegroundColor Yellow
ssh $SSH_USER@$SERVER_IP @"
    sleep 3
    echo '=== 后端端口检测 ==='
    netstat -tlnp | grep :$PORT || ss -tlnp | grep :$PORT
    echo '=== 后端日志尾部 ==='
    tail -20 $REMOTE_BASE/logs/blog_$PORT.log
"@

Write-Host "`n=== 部署完成 ===" -ForegroundColor Green
Write-Host "前端访问地址: http://$SERVER_IP/blog_$PORT/"
Write-Host "后端API地址: http://$SERVER_IP:$PORT/api/articles"
Write-Host "后端日志: ssh $SSH_USER@$SERVER_IP 'tail -f $REMOTE_BASE/logs/blog_$PORT.log'"
Write-Host "停止服务: ssh $SSH_USER@$SERVER_IP 'kill \$(lsof -t -i:$PORT)'"
