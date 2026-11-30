output "bucket_name" {
  value       = google_storage_bucket.healthier-swap.name
  description = "GCS bucket for raw Parquet files (ingestion writes here)"
}

output "raw_dataset_id" {
  value       = google_bigquery_dataset.raw.dataset_id
  description = "BigQuery dataset for raw data (ingestion loads here, dbt reads from here)"
}

output "processed_dataset_id" {
  value       = google_bigquery_dataset.processed.dataset_id
  description = "BigQuery dataset for dbt models (staging and marts)"
}

output "pipeline_sa_email" {
  value       = google_service_account.pipeline_sa.email
  description = "Service account used by Airflow, ingestion and dbt"
}
