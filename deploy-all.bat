@echo off
chcp 65001 >nul
echo ========================================
echo  博客项目完整部署脚本 (端口 10013)
echo ========================================
echo.

echo 步骤1: 部署后端...
call deploy-backend.bat
if errorlevel 1 (
    echo 后端部署失败！
    exit /b 1
)
echo.

echo 步骤2: 部署前端...
call deploy-frontend.bat
if errorlevel 1 (
    echo 前端部署失败！
    exit /b 1
)
echo.

echo ========================================
echo  完整部署成功！
echo  访问地址: http://49.235.161.106:10013
echo ========================================
