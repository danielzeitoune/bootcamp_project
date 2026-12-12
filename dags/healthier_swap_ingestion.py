import os

import pendulum
from airflow import DAG
from airflow.operators.python import PythonOperator
from airflow.operators.bash import BashOperator


from ingestion.extract import extract_us_products
from ingestion.upload import upload_blob
from ingestion.load import load_to_bigquery


with DAG(
    dag_id='healthier_swap_ingestion',
    start_date=pendulum.datetime(2026, 12, 11, tz='America/Sao_Paulo'),
    schedule=None,
    catchup=False,
) as dag:

    extract_task = PythonOperator(
        task_id='extract',
        python_callable=extract_us_products,
        op_kwargs={
            'output_path': os.path.join(os.environ['AIRFLOW_HOME'], 'data', 'food_us.parquet'),
        },
    )

    upload_task = PythonOperator(
        task_id='upload',
        python_callable=upload_blob,
        op_kwargs={
            'bucket_name': os.environ['GCS_BUCKET_NAME'],
            'source_file_name': "{{ ti.xcom_pull(task_ids='extract') }}",
            'run_date': '{{ ds }}',
        },
    )

    load_task = PythonOperator(
        task_id='load',
        python_callable=load_to_bigquery,
        op_kwargs={
            'gcs_uri': "{{ ti.xcom_pull(task_ids='upload') }}",
            'table_id': os.environ['BQ_RAW_TABLE_ID'],
        },
    )

    dbt_task = BashOperator(
        task_id='dbt_build',
        bash_command='dbt build --project-dir /app/airflow/dbt_models',
    )

    extract_task >> upload_task >> load_task >> dbt_task
