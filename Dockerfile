# base image
FROM python:3.12.8-slim

# só durante o build, instala pacotes do sistema sem parar para fazer perguntas
ARG DEBIAN_FRONTEND=noninteractive
# mostra os prints do Python
ENV PYTHONUNBUFFERED=1
# Pasta "casa" do Airflow dentro do container: config, dags/ e logs/ ficam aqui
ENV AIRFLOW_HOME=/app/airflow

# pasta de trabalho local
WORKDIR ${AIRFLOW_HOME}

#copia o entrypoint.sh pra imagem
COPY scripts scripts
# deixa o arquivo executavel
RUN chmod +x scripts/entrypoint.sh

# copia as dependecias para a pasta atual (./ = WORKDIR = /app/airflow)
COPY pyproject.toml poetry.lock ./
# Atualiza o pip, instala o Poetry e instala as dependências do projeto
RUN pip install --no-cache-dir --upgrade pip \
    && pip install --no-cache-dir poetry \
    && poetry install --only main --no-root
