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

# 准备 curl 命令的 -F 参数
# 使用 find 和 while read 循环来处理所有文件，包括那些文件名中包含空格或特殊字符的文件
CURL_ARGS=()
while IFS= read -r -d '' file; do
    # 获取相对于源文件夹父目录的路径，以包含源文件夹本身
    # 使用 realpath 来处理相对路径和绝对路径
    base_folder_parent=$(dirname "$(realpath "$FOLDER_PATH")")
    full_file_path=$(realpath "$file")
    relative_path="${full_file_path#$base_folder_parent/}"
    CURL_ARGS+=(-F "files=@\"$file\";filename=\"$relative_path\"")
done < <(find "$FOLDER_PATH" -type f -print0)

# 执行上传
if [ ${#CURL_ARGS[@]} -eq 0 ]; then
    echo "文件夹 '$FOLDER_PATH' 中没有文件可上传。"
    exit 0
fi

echo "正在上传文件夹 '$FOLDER_PATH'..."
# 使用 eval 来正确处理带有空格和引号的参数
eval curl -X POST "${CURL_ARGS[@]}" "$UPLOAD_URL"
echo -e "\n上传完成。"
