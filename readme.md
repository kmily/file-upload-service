# 文件上传服务

这是一个使用 Python 和 FastAPI 构建的简单文件上传服务。

## 功能

*   通过 REST API 端点上传文件。
*   可配置的端口和上传目录。
*   详细的日志记录。
*   支持 Docker，方便部署。

## 环境要求

*   Python 3.9+
*   Docker (用于容器化部署)

## 安装

1.  克隆仓库：
    ```bash
    git clone <repository-url>
    cd file-upload-service
    ```

2.  安装依赖：
    ```bash
    pip install -r requirements.txt
    ```

## 使用方法

### 本地运行

1.  启动服务：
    ```bash
    python main.py
    ```
    服务默认将在 `http://localhost:8000` 启动。

2.  上传单个文件：
    使用 `curl` 等工具上传文件到 `/upload/` 端点：
    ```bash
    curl -X POST -F "file=@/path/to/your/file.txt" http://localhost:8000/upload/
    ```

3.  上传文件夹或多个文件：
    使用 `/upload-files/` 端点可以上传多个文件并保留其目录结构。您需要为每个文件指定其在目标位置的相对路径。
    
    例如，要上传一个名为 `my-folder` 的文件夹，其中包含 `file1.txt` 和 `subfolder/file2.txt`，可以使用以下 `curl` 命令：
    ```bash
    curl -X POST \
      -F "files=@/path/to/my-folder/file1.txt;filename=my-folder/file1.txt" \
      -F "files=@/path/to/my-folder/subfolder/file2.txt;filename=my-folder/subfolder/file2.txt" \
      http://localhost:8000/upload-files/
    ```
    **注意**: `filename` 参数用于指定文件在服务器上保存的相对路径。

    **使用脚本上传整个文件夹**
    
    为了方便地上传整个文件夹，项目提供了适用于不同操作系统的脚本。

    **对于 Linux / macOS (Bash/Zsh):**
    
    1.  首先，给脚本添加执行权限：
        ```bash
        chmod +x upload_folder.sh
        ```
    
    2.  然后，使用以下命令来上传您的文件夹：
        ```bash
        ./upload_folder.sh /path/to/your/folder http://localhost:8000/upload-files/
        ```
    
    **对于 Windows:**

    项目提供了两种适用于 Windows 的脚本：一个批处理文件 (`.bat`) 和一个 PowerShell 脚本 (`.ps1`)。推荐使用 `.bat` 文件，因为它具有最好的兼容性。

    **方法一: 使用批处理文件 (推荐)**
    
    1.  打开命令提示符 (CMD)。
    2.  直接运行 `upload_folder.bat` 脚本：
        ```cmd
        upload_folder.bat "C:\path\to\your\folder" "http://localhost:8000/upload-files/"
        ```

    **方法二: 使用 PowerShell 脚本**
    
    1.  首先，您可能需要调整 PowerShell 的执行策略以允许运行本地脚本。以管理员身份打开 PowerShell 并运行：
        ```powershell
        Set-ExecutionPolicy RemoteSigned -Scope Process
        ```
        **注意**: 这仅在当前 PowerShell 进程中生效。
    
    2.  然后，在普通的 PowerShell 窗口中，使用以下命令来上传您的文件夹：
        ```powershell
        .\upload_folder.ps1 -FolderPath "C:\path\to\your\folder" -UploadUrl "http://localhost:8000/upload-files/"
        ```
    这些脚本会自动查找指定文件夹中的所有文件，并通过一次 `curl` 请求将它们全部上传。上传后，服务器上的文件结构将包含您上传的文件夹本身。例如，上传 `C:\my-folder` 会在服务器的上传目录下创建一个 `my-folder` 文件夹。

### 使用 Docker 运行

1.  构建 Docker 镜像：
    ```bash
    docker build -t file-upload-service .
    ```

2.  运行 Docker 容器：
    ```bash
    docker run -p 8000:8000 -v $(pwd)/uploads:/app/uploads -v $(pwd)/logs:/app/logs file-upload-service
    ```
    此命令会将本地的 `uploads` 和 `logs` 目录映射到容器中的相应目录，以确保数据持久化。

## 配置

您可以使用环境变量来配置服务：

*   `PORT`: 服务监听的端口 (默认: `8000`)。
*   `UPLOAD_FOLDER`: 用于存储上传文件的目录 (默认: `uploads`)。
*   `ROOT_PATH`: 服务的前置地址 (例如 `/api/v1`) (默认: `""`)。

使用自定义配置运行的示例：
```bash
export PORT=8080
export UPLOAD_FOLDER=my_uploads
export ROOT_PATH=/api/v1
python main.py
```

或者使用 Docker：
```bash
docker run -p 8080:8080 -e PORT=8080 -e UPLOAD_FOLDER=/app/my_uploads -e ROOT_PATH=/api/v1 -v $(pwd)/my_uploads:/app/my_uploads -v $(pwd)/logs:/app/logs file-upload-service
