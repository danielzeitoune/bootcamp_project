resource "google_service_account" "pipeline_sa" {
  account_id   = "${var.project_name}-pipeline"
  display_name = "Healthier Swap Pipeline"
  description  = "Runs ingestion (GCS + BigQuery raw) and dbt (BigQuery processed)"
}

resource "google_storage_bucket_iam_member" "pipeline_bucket" {
  bucket = google_storage_bucket.healthier-swap.name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${google_service_account.pipeline_sa.email}"
}

resource "google_project_iam_member" "pipeline_bq_user" {
  project = var.project_id
  role    = "roles/bigquery.jobUser"
  member  = "serviceAccount:${google_service_account.pipeline_sa.email}"
}
resource "google_bigquery_dataset_iam_member" "pipeline_raw_dataset" {
  dataset_id = google_bigquery_dataset.raw.dataset_id
  role       = "roles/bigquery.dataEditor"
  member     = "serviceAccount:${google_service_account.pipeline_sa.email}"
}

resource "google_bigquery_dataset_iam_member" "pipeline_processed_dataset" {
  dataset_id = google_bigquery_dataset.processed.dataset_id
  role       = "roles/bigquery.dataEditor"
  member     = "serviceAccount:${google_service_account.pipeline_sa.email}"
}
