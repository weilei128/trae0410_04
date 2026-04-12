@echo off
chcp 65001 >nul
echo ========================================
echo  博客前端部署脚本 (端口 10013)
echo ========================================
echo.

set SERVER_IP=49.235.161.106
set SERVER_USER=root
set PORT=10013
set REMOTE_DIR=/opt/blog-%PORT%

echo [1/4] 前端打包中...
cd frontend
call npm run build
if errorlevel 1 (
    echo 前端打包失败！
    exit /b 1
)
cd ..
echo 前端打包完成！
echo.

echo [2/4] 上传前端文件到服务器...
ssh %SERVER_USER%@%SERVER_IP% "mkdir -p %REMOTE_DIR%/dist"
scp -r frontend/dist/* %SERVER_USER%@%SERVER_IP%:%REMOTE_DIR%/dist/
if errorlevel 1 (
    echo 上传失败！
    exit /b 1
)
echo 上传完成！
echo.

echo [3/4] 配置 Nginx...
ssh %SERVER_USER%@%SERVER_IP% "cat > /etc/nginx/conf.d/blog-%PORT%.conf << 'EOF'
server {
    listen %PORT%;
    server_name _;
    
    root %REMOTE_DIR%/dist;
    index index.html;
    
    # 前端页面
    location / {
        try_files \$uri \$uri/ /index.html;
    }
    
    # API 代理到后端
    location /api/ {
        proxy_pass http://127.0.0.1:%PORT%;
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
    }
}
EOF"
echo Nginx 配置完成！
echo.

echo [4/4] 重启 Nginx...
ssh %SERVER_USER%@%SERVER_IP% "nginx -t && systemctl reload nginx"
if errorlevel 1 (
    echo Nginx 重启失败！
    exit /b 1
)
echo Nginx 重启完成！
echo.

echo ========================================
echo  前端部署成功！
echo  访问地址: http://%SERVER_IP%:%PORT%
echo ========================================
