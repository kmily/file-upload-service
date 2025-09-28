import uvicorn
from fastapi import FastAPI, File, UploadFile
from fastapi.responses import JSONResponse
import os
import logging
from logging.handlers import TimedRotatingFileHandler
from config import UPLOAD_FOLDER, PORT, ROOT_PATH
from typing import List
import pathlib

# 如果日志目录不存在，则创建
os.makedirs("logs", exist_ok=True)

# 配置日志
log_formatter = logging.Formatter('%(asctime)s - %(levelname)s - %(message)s')
log_file = 'logs/app.log'
handler = TimedRotatingFileHandler(log_file, when="midnight", interval=1, backupCount=7)
handler.setFormatter(log_formatter)
logger = logging.getLogger()
logger.setLevel(logging.INFO)
logger.addHandler(handler)
# 同时输出到控制台
stream_handler = logging.StreamHandler()
stream_handler.setFormatter(log_formatter)
logger.addHandler(stream_handler)


app = FastAPI(root_path=ROOT_PATH)

# 如果上传目录不存在，则创建
os.makedirs(UPLOAD_FOLDER, exist_ok=True)

@app.post("/upload/")
async def create_upload_file(file: UploadFile = File(...)):
    try:
        file_path = os.path.join(UPLOAD_FOLDER, file.filename)
        with open(file_path, "wb") as buffer:
            buffer.write(await file.read())
        logger.info(f"Successfully uploaded file: {file.filename} to {file_path}")
        return JSONResponse(status_code=200, content={"message": "File uploaded successfully", "filename": file.filename})
    except Exception as e:
        logger.error(f"Failed to upload file: {e}")
        return JSONResponse(status_code=500, content={"message": "File upload failed"})

@app.post("/upload-files/")
async def create_upload_files(files: List[UploadFile] = File(...)):
    """
    接收多个文件并保持其相对目录结构进行上传。
    客户端需要在 multipart/form-data 请求中为每个文件提供其相对路径作为文件名。
    """
    for file in files:
        try:
            # 构造目标路径
            dest_path = pathlib.Path(UPLOAD_FOLDER).joinpath(file.filename)
            
            # 安全检查：确保解析后的路径确实在上传目录内，防止路径遍历攻击。
            upload_root = pathlib.Path(UPLOAD_FOLDER).resolve()
            if not dest_path.resolve().is_relative_to(upload_root):
                logger.warning(f"检测到路径遍历攻击，已跳过文件: '{file.filename}'")
                continue

            # 如果父目录不存在，则创建
            dest_path.parent.mkdir(parents=True, exist_ok=True)

            # 写入文件
            with open(dest_path, "wb") as buffer:
                buffer.write(await file.read())
            logger.info(f"成功上传文件: {file.filename} 到 {dest_path}")

        except Exception as e:
            logger.error(f"上传文件 {file.filename} 失败: {e}")
            # 即使单个文件失败，也继续处理下一个文件
            
    return JSONResponse(status_code=200, content={"message": "文件上传处理完成。"})


@app.get("/")
def read_root():
    logger.info("根路由被访问。")
    return {"message": "欢迎使用文件上传服务。"}

if __name__ == "__main__":
    logger.info(f"Starting server on port {PORT}")
    uvicorn.run(app, host="0.0.0.0", port=PORT)
