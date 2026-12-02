resource "google_bigquery_dataset" "raw" {
  dataset_id                 = "healthier_swap_raw"
  description                = "Raw Open Food Facts data (US yogurts) loaded from GCS"
  location                   = var.region
  delete_contents_on_destroy        = true

  labels = {
    environment = var.environment
    managed_by  = "terraform"
  }
}

resource "google_bigquery_dataset" "processed" {
  dataset_id                 = "healthier_swap_processed"
  description                = "Cleaned and modeled data produced by dbt (staging and marts)"
  location                   = var.region
  delete_contents_on_destroy = true

  labels = {
    environment = var.environment
    managed_by  = "terraform"
  }
}
