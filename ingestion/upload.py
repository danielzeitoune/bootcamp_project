from datetime import date
from google.cloud import storage
import os
from pathlib import Path


# template oficial GCP
def upload_blob(bucket_name, source_file_name, run_date):
    """Uploads a file to the bucket."""
    if isinstance(run_date, str):
        run_date = date.fromisoformat(run_date)
    # pega só o nome do arquivo dentro do caminho dele para ser usado no blob name
    file_name = Path(source_file_name).name
    # caminho do arquivo no bucket, com a data do conteúdo
    destination_blob_name = (
        f"raw/hugging-face/usa/food/{run_date:%Y/%m/%d}/{file_name}"
    )
    # inicia o client
    client = storage.Client()
    # pede ao client uma referência ao bucket com esse nome
    bucket = client.bucket(bucket_name)
    # blob = arquivo dentro do bucket. Aqui criamos uma referência para ele no bucket
    blob = bucket.blob(destination_blob_name)
    # faz o upload do blob no bucket
    blob.upload_from_filename(source_file_name)
    print(f"File {source_file_name} uploaded to {destination_blob_name}.")

    # retornando caminho final do arquivo dentro do bucket
    return f"gs://{bucket_name}/{destination_blob_name}"


if __name__ == "__main__":
    bucket_name = os.environ("GCS_BUCKET_NAME")
    run_date = date(2026, 12, 4)  # dia em que o food_us.parquet foi extraído
    gcs_uri = upload_blob(bucket_name, "data/food_us.parquet", run_date)
    print(gcs_uri)
