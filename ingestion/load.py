from google.cloud import bigquery


def load_to_bigquery(gcs_uri: str, table_id: str) -> int:
    """Carrega o Parquet do GCS na tabela raw, substituindo os dados. Retorna o número de linhas."""

    # inicia o client do BigQuery
    client = bigquery.Client()

    # configura o load e lê o arquivo como Parquet
    job_config = bigquery.LoadJobConfig(
        write_disposition=bigquery.WriteDisposition.WRITE_TRUNCATE,
        source_format=bigquery.SourceFormat.PARQUET,
    )
    # faz as colunas de lista do Parquet virarem listas simples no BigQuery
    parquet_options = bigquery.format_options.ParquetOptions()
    parquet_options.enable_list_inference = True
    job_config.parquet_options = parquet_options

    # dispara o job de load e o BigQuery lê o arquivo direto do bucket
    load_job = client.load_table_from_uri(
        gcs_uri, table_id, job_config=job_config
    )

    # espera o job terminar (se o load falhar, o erro aparece aqui)
    load_job.result()

    # busca a tabela atualizada e confere quantas linhas ela tem
    destination_table = client.get_table(table_id)
    print("Loaded {} rows.".format(destination_table.num_rows))

    # devolve o número de linhas para quem chamou a função
    return destination_table.num_rows

if __name__ == "__main__":
    table_id = "wagon-bootcamp-0901.healthier_swap_raw.raw_products"
    gcs_uri = "gs://wagon-bootcamp-0901-healthier-swap-bucket/raw/hugging-face/usa/food/2026/12/04/food_us.parquet"
    rows = load_to_bigquery(gcs_uri, table_id)
    print(rows)
