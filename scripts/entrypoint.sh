#!/bin/bash

# Prepara o banco de metadados no Postgres, cria ou atualiza
poetry run airflow db migrate

# Cria o usuário para entrar na UI, se já existir avisa e segue
poetry run airflow users create \
    --role Admin \
    --username admin \
    --password admin \
    --email admin@example.com \
    --firstname admin \
    --lastname admin

# liga a interface
poetry run airflow webserver

# Prepara o banco de metadados no Postgres, cria ou atualiza
poetry run airflow db migrate
