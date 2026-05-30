@echo off
chcp 65001 > nul
cd /d "%~dp0prototype"
echo 一号仓网页服务已启动
echo.
echo 电脑浏览器打开：
echo http://127.0.0.1:8090/
echo.
echo 手机打开：
echo 请确保手机和电脑在同一个网络，然后访问：
echo http://192.168.1.10:8090/
echo.
echo 如果手机打不开，请检查 Windows 防火墙是否允许 Python 访问专用网络。
echo 关闭这个窗口会停止网页服务。
echo.
"C:\Users\10236\.cache\codex-runtimes\codex-primary-runtime\dependencies\python\python.exe" -m http.server 8090 --bind 0.0.0.0
