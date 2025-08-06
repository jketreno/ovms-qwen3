FROM python:3.10-slim

# Install system dependencies
RUN apt-get update && apt-get install -y \
    curl \
    git \
    wget \
    build-essential \
    && rm -rf /var/lib/apt/lists/*

# Set working directory
WORKDIR /app

COPY /requirements.txt /app/
RUN pip install --no-cache-dir -r requirements.txt

# Copy export script
RUN curl -s -o /app/export_model.py \
    https://raw.githubusercontent.com/openvinotoolkit/model_server/releases/2025/2/demos/common/export_models/export_model.py \
    && chmod +x /app/export_model.py    

# Create models directory
RUN mkdir -p /app/models

CMD ["python", "--version"]

RUN pip install --no-cache-dir openai
