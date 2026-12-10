# syntax=docker/dockerfile:1
FROM python:3.11-slim
WORKDIR /app
ENV PYTHONUNBUFFERED=1 PYTHONDONTWRITEBYTECODE=1 TZ=Asia/Kolkata APP_KIND=Freight PERSIST_DIR=/app/data HF_HOME=/models/huggingface PIP_DEFAULT_TIMEOUT=300 PIP_RETRIES=10 HF_HUB_DOWNLOAD_TIMEOUT=300 HF_HUB_ETAG_TIMEOUT=30
ARG TORCH_INDEX=https://download.pytorch.org/whl/cpu
ARG GPU_BUILD=0
ARG GGUF_BUILD=0
RUN apt-get update && apt-get install -y --no-install-recommends build-essential curl libgomp1 ca-certificates tzdata && rm -rf /var/lib/apt/lists/*
COPY requirements.txt .
RUN --mount=type=cache,target=/root/.cache/pip python -m pip install --timeout 300 --retries 10 'torch>=2.6,<3' --index-url "$TORCH_INDEX"
RUN --mount=type=cache,target=/root/.cache/pip python -m pip install --timeout 300 --retries 10 -r requirements.txt && if [ "$GPU_BUILD" = "1" ]; then python -m pip install --timeout 300 --retries 10 'bitsandbytes==0.46.1'; fi && if [ "$GGUF_BUILD" = "1" ]; then CMAKE_BUILD_PARALLEL_LEVEL=2 CMAKE_ARGS="-DGGML_NATIVE=OFF -DGGML_BLAS=OFF -DGGML_OPENMP=ON" python -m pip install --timeout 300 --retries 10 llama-cpp-python==0.3.9; fi && python -m pip check
COPY . .
RUN mkdir -p /app/data /models/huggingface /app/knowledge/rag_import && python -m compileall -q -x 'reference/' /app && groupadd -g 10001 appuser && useradd -m -u 10001 -g 10001 appuser && chown -R appuser:appuser /app /models/huggingface && chmod +x /app/entrypoint.sh
USER appuser
ENTRYPOINT ["/app/entrypoint.sh"]
EXPOSE 8000
CMD ["uvicorn", "--app-dir", "app", "server:app", "--host", "0.0.0.0", "--port", "8000"]
