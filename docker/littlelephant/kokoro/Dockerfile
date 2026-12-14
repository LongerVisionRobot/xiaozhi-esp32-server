# Little Elephant local TTS (Kokoro-82M, Apache-2.0), Ubuntu 26.04 + Python 3.14, CPU.
# kokoro/misaki declare python<3.13; they import and run on 3.14, so they are
# installed with --no-deps and their dependencies are listed here explicitly
# (skipping spacy-curated-transformers, which pins an old spaCy without 3.14 wheels).
FROM ubuntu:26.04
ENV DEBIAN_FRONTEND=noninteractive PYTHONUNBUFFERED=1 PIP_NO_CACHE_DIR=1 \
    HF_HUB_OFFLINE=1 TRANSFORMERS_OFFLINE=1 KOKORO_MODELS=/models TZ=America/Vancouver
RUN apt-get update && apt-get install -y --no-install-recommends \
        python3 python3-venv espeak-ng libsndfile1 tzdata ca-certificates && \
    rm -rf /var/lib/apt/lists/*
RUN python3 -m venv /opt/venv
ENV PATH=/opt/venv/bin:$PATH
RUN pip install --upgrade pip && \
    pip install --extra-index-url https://download.pytorch.org/whl/cpu torch && \
    pip install "spacy>=3.8.21" huggingface-hub loguru numpy transformers addict regex \
        espeakng-loader num2words phonemizer-fork cn2an jieba ordered-set pypinyin \
        pypinyin-dict soundfile fastapi uvicorn && \
    pip install --no-deps --ignore-requires-python kokoro misaki && \
    pip check
WORKDIR /app
COPY app.py .
EXPOSE 8880
CMD ["uvicorn", "app:app", "--host", "0.0.0.0", "--port", "8880"]
