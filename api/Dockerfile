# base image
FROM python:3.12.8-slim

# mostra os prints do Python na hora
ENV PYTHONUNBUFFERED=1

WORKDIR /app

# 1. dependências primeiro: mudam pouco, então ficam em cache
COPY pyproject.toml poetry.lock ./
RUN pip install --no-cache-dir --upgrade pip \
    && pip install --no-cache-dir poetry \
    && poetry install --only api --no-root

# 2. código por último: muda sempre, então só esta camada é refeita
COPY api api

# 3. liga o servidor, escutando em todas as interfaces e na porta que o Cloud Run definir
CMD poetry run uvicorn api.main:app --host 0.0.0.0 --port ${PORT:-8080}
