#!/bin/bash

# 检查参数
if [ "$#" -ne 2 ]; then
    echo "用法: $0 <要上传的文件夹路径> <上传URL>"
    echo "示例: $0 ./my-folder http://localhost:8000/upload-files/"
    exit 1
fi

FOLDER_PATH=$1
UPLOAD_URL=$2

# 检查文件夹是否存在
if [ ! -d "$FOLDER_PATH" ]; then
    echo "错误: 文件夹 '$FOLDER_PATH' 不存在。"
    exit 1
fi

# 查找文件并逐个上传
# 使用 find 和 while read 循环来处理所有文件
# -print0 和 -d '' 确保能正确处理包含空格或特殊字符的文件名
file_count=0
success_count=0
find "$FOLDER_PATH" -type f -print0 | while IFS= read -r -d '' file; do
    file_count=$((file_count + 1))
    
    # 获取相对于源文件夹父目录的路径，以包含源文件夹本身
    # 使用 realpath 来处理相对路径和绝对路径
    base_folder_parent=$(dirname "$(realpath "$FOLDER_PATH")")
    full_file_path=$(realpath "$file")
    relative_path="${full_file_path#$base_folder_parent/}"

    echo "正在上传文件 ($file_count): $relative_path ..."
    
    # 执行上传
    # 使用 -w "\n%{http_code}" 来获取HTTP状态码，同时不影响响应体的输出
    # 这种方法兼容不支持 --fail-with-body 的旧版 curl
    output=$(curl --silent -w "\n%{http_code}" -X POST -F "files=@\"$file\";filename=\"$relative_path\"" "$UPLOAD_URL")
    
    # 提取HTTP状态码和响应体
    http_code=$(echo "$output" | tail -n1)
    response_body=$(echo "$output" | sed '$d')

    # 检查HTTP状态码是否为 2xx
    if [[ $http_code -ge 200 && $http_code -lt 300 ]]; then
        echo "上传成功: $relative_path"
        success_count=$((success_count + 1))
    else
        echo "上传失败: $relative_path (HTTP Status: $http_code)"
        echo "服务器响应: $response_body"
    fi
done

# 最终报告
if [ "$file_count" -eq 0 ]; then
    echo "文件夹 '$FOLDER_PATH' 中没有文件可上传。"
else
    echo -e "\n上传完成。"
    echo "总文件数: $file_count"
    echo "成功上传: $success_count"
    echo "失败上传: $((file_count - success_count))"
fi
