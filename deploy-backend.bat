@echo off
chcp 65001 >nul
echo ========================================
echo  博客后端部署脚本 (端口 10013)
echo ========================================
echo.

set SERVER_IP=49.235.161.106
set SERVER_USER=root
set PORT=10013
set REMOTE_DIR=/opt/blog-%PORT%
set JAR_NAME=blog-1.0.0.jar

echo [1/5] 后端打包中...
cd backend
call mvn clean package -DskipTests
if errorlevel 1 (
    echo 后端打包失败！
    exit /b 1
)
cd ..
echo 后端打包完成！
echo.

echo [2/5] 关闭旧进程 (端口 %PORT%)...
ssh %SERVER_USER%@%SERVER_IP% "pkill -f 'java.*%JAR_NAME%.*%PORT%' 2>/dev/null || true"
echo 旧进程已清理！
echo.

echo [3/5] 上传 JAR 包到服务器...
ssh %SERVER_USER%@%SERVER_IP% "mkdir -p %REMOTE_DIR%/logs"
scp backend/target/%JAR_NAME% %SERVER_USER%@%SERVER_IP%:%REMOTE_DIR%/
if errorlevel 1 (
    echo 上传失败！
    exit /b 1
)
echo 上传完成！
echo.

echo [4/5] 启动后端服务...
ssh %SERVER_USER%@%SERVER_IP% "cd %REMOTE_DIR% && nohup java -jar %JAR_NAME% --server.port=%PORT% > logs/app.log 2>&1 &"
timeout /t 3 /nobreak >nul

echo 检查服务状态...
ssh %SERVER_USER%@%SERVER_IP% "ps aux | grep -v grep | grep '%JAR_NAME%' | grep '%PORT%'"
if errorlevel 1 (
    echo 服务启动可能失败，请检查日志！
) else (
    echo 服务启动成功！
)
echo.

echo [5/5] 查看最近日志...
ssh %SERVER_USER%@%SERVER_IP% "tail -n 20 %REMOTE_DIR%/logs/app.log"
echo.

echo ========================================
echo  后端部署完成！
echo  API 地址: http://%SERVER_IP%:%PORT%/api/articles
echo  日志文件: %REMOTE_DIR%/logs/app.log
echo  查看日志: ssh %SERVER_USER%@%SERVER_IP% "tail -f %REMOTE_DIR%/logs/app.log"
echo ========================================
