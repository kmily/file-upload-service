# 使用官方 Python 运行时作为父镜像
FROM python:3.9-slim

# 设置容器中的工作目录
WORKDIR /app

# 将当前目录内容复制到容器的 /app 目录下
COPY . /app

# 安装 requirements.txt 中指定的任何所需包
RUN pip install --no-cache-dir -r requirements.txt

# 使容器的 8000 端口可供外部访问
EXPOSE 8000

# 定义环境变量
ENV UPLOAD_FOLDER=/app/uploads
ENV PORT=8000
ENV ROOT_PATH=""

# 容器启动时运行 main.py
CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]
