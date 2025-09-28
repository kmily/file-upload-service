import os

# 从环境变量中获取配置，并提供默认值
UPLOAD_FOLDER = os.environ.get('UPLOAD_FOLDER', 'uploads')
PORT = int(os.environ.get('PORT', 8000))
ROOT_PATH = os.environ.get('ROOT_PATH', '')
