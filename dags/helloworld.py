from airflow import DAG
from airflow.operators.python import PythonOperator
import pendulum


def hello_world():
    print('hello world')


with DAG(
    dag_id='dag_test',
    start_date=pendulum.datetime(2026, 12, 11, tz='America/Sao_Paulo'),
    schedule=None,
    catchup=False,
) as dag:

    hello_task = PythonOperator(
        task_id='hello_task',
        python_callable=hello_world,
    )
