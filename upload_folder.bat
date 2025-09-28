@echo off
:: 切换到 UTF-8 代码页以正确显示中文字符
chcp 65001 >nul
setlocal enabledelayedexpansion

:: 检查参数
if "%~1"=="" (
    echo 用法: %~n0 ^<要上传的文件夹路径^> ^<上传URL^>
    echo 示例: %~n0 "C:\Users\YourUser\Desktop\my-folder" "http://localhost:8000/upload-files/"
    exit /b 1
)
if "%~2"=="" (
    echo 用法: %~n0 ^<要上传的文件夹路径^> ^<上传URL^>
    echo 示例: %~n0 "C:\Users\YourUser\Desktop\my-folder" "http://localhost:8000/upload-files/"
    exit /b 1
)

set "FOLDER_PATH=%~1"
set "UPLOAD_URL=%~2"

:: 检查 curl.exe 是否存在
where curl.exe >nul 2>nul
if %errorlevel% neq 0 (
    echo 错误: curl.exe 未找到。请确保 curl 已安装并在系统的 PATH 环境变量中。
    exit /b 1
)

:: 检查文件夹是否存在
if not exist "%FOLDER_PATH%\" (
    echo 错误: 文件夹 "%FOLDER_PATH%" 不存在。
    exit /b 1
)

echo 正在准备上传文件夹: "%FOLDER_PATH%"

:: 获取文件夹的绝对路径及其父目录的路径
for %%i in ("%FOLDER_PATH%") do set "FULL_FOLDER_PATH=%%~fi"
for %%i in ("!FULL_FOLDER_PATH!\..") do set "PARENT_FOLDER=%%~fi"

set "CURL_ARGS="

:: 递归查找所有文件并构建 curl 参数
for /r "%FOLDER_PATH%" %%f in (*) do (
    set "FILE_PATH=%%f"
    :: 获取相对于父目录的路径，以包含顶层文件夹
    set "RELATIVE_PATH=!FILE_PATH:%PARENT_FOLDER%\=!"
    :: 将路径中的反斜杠 \ 替换为正斜杠 /
    set "RELATIVE_PATH_FWD=!RELATIVE_PATH:\=/!"
    set "CURL_ARGS=!CURL_ARGS! -F "files=@%%f;filename=!RELATIVE_PATH_FWD!""
)

if not defined CURL_ARGS (
    echo 在文件夹 "%FOLDER_PATH%" 中没有找到可上传的文件。
    exit /b 0
)

echo 开始上传...
:: 执行 curl 命令
curl.exe -X POST %CURL_ARGS% "%UPLOAD_URL%"
echo.
echo 上传完成。

endlocal
