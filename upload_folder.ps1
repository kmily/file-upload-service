<#
.SYNOPSIS
    Uploads a folder recursively to the file upload service.

.DESCRIPTION
    This script finds all files in a specified folder and uploads them to the
    server, preserving the directory structure. It requires curl to be available
    in the system's PATH.

.PARAMETER FolderPath
    The path to the folder you want to upload.

.PARAMETER UploadUrl
    The URL of the upload endpoint (e.g., http://localhost:8000/upload-files/).

.EXAMPLE
    .\upload_folder.ps1 -FolderPath "C:\Users\YourUser\Desktop\my-folder" -UploadUrl "http://localhost:8000/upload-files/"
#>
param(
    [Parameter(Mandatory=$true)]
    [string]$FolderPath,

    [Parameter(Mandatory=$true)]
    [string]$UploadUrl
)

# 确保 curl 命令可用
if (-not (Get-Command curl.exe -ErrorAction SilentlyContinue)) {
    Write-Error "错误: curl.exe 未找到。请确保 curl 已安装并在系统的 PATH 环境变量中。"
    exit 1
}

# 解析文件夹的绝对路径
$absoluteFolderPath = (Resolve-Path -LiteralPath $FolderPath).Path

# 检查文件夹是否存在
if (-not (Test-Path -LiteralPath $absoluteFolderPath -PathType Container)) {
    Write-Error "错误: 文件夹 '$absoluteFolderPath' 不存在。"
    exit 1
}

Write-Host "正在准备上传文件夹: $absoluteFolderPath"

# 递归获取所有文件 (兼容旧版 PowerShell)
$filesToUpload = Get-ChildItem -Path $absoluteFolderPath -Recurse | Where-Object { -not $_.PSIsContainer }

if ($null -eq $filesToUpload -or $filesToUpload.Count -eq 0) {
    Write-Host "在文件夹 '$absoluteFolderPath' 中没有找到可上传的文件。"
    exit 0
}

# 为 curl 命令构建 -F 参数列表
$curlArgs = @()
foreach ($file in $filesToUpload) {
    # 获取源文件夹的父目录
    $parentFolder = (Get-Item -LiteralPath $absoluteFolderPath).Parent.FullName
    # 获取相对于源文件夹父目录的路径，以包含源文件夹本身
    $relativePath = $file.FullName.Substring($parentFolder.Length + 1).Replace('\', '/')
    $curlArgs += "-F", "files=@`"$($file.FullName)`";filename=`"$relativePath`""
}

Write-Host "开始上传..."
# 使用 splatting (@) 将参数数组传递给 curl.exe
# 这可以确保带空格的路径被正确处理
curl.exe -X POST @curlArgs $UploadUrl
Write-Host "上传完成。"
