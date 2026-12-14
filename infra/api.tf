# APIs do GCP que precisam estar ativas no projeto
resource "google_project_service" "artifact_registry" {
  service            = "artifactregistry.googleapis.com"
  disable_on_destroy = false
}

resource "google_project_service" "cloud_run" {
  service            = "run.googleapis.com"
  disable_on_destroy = false
}

# Repositório de imagens Docker da API
resource "google_artifact_registry_repository" "api" {
  location      = var.region
  repository_id = "${var.project_name}-api"
  format        = "DOCKER"
  description   = "Docker images for the Healthier Swap API"

  depends_on = [google_project_service.artifact_registry]
}

# Service account da API: só leitura
resource "google_service_account" "api_sa" {
  account_id   = "${var.project_name}-api"
  display_name = "Healthier Swap API"
  description  = "Runs the Cloud Run API (read-only access to BigQuery)"
}

# Permite criar jobs de consulta no projeto
resource "google_project_iam_member" "api_bq_job_user" {
  project = var.project_id
  role    = "roles/bigquery.jobUser"
  member  = "serviceAccount:${google_service_account.api_sa.email}"
}

# Leitura do dataset processed (onde está o mart)
resource "google_bigquery_dataset_iam_member" "api_processed_viewer" {
  dataset_id = google_bigquery_dataset.processed.dataset_id
  role       = "roles/bigquery.dataViewer"
  member     = "serviceAccount:${google_service_account.api_sa.email}"
}

# Leitura do dataset raw: necessária enquanto o mart for uma view.
# Se o mart virar table, este bloco pode sair.
resource "google_bigquery_dataset_iam_member" "api_raw_viewer" {
  dataset_id = google_bigquery_dataset.raw.dataset_id
  role       = "roles/bigquery.dataViewer"
  member     = "serviceAccount:${google_service_account.api_sa.email}"
}

variable "api_image_tag" {
  type        = string
  default     = "v1"
  description = "Tag of the API image in Artifact Registry to deploy"
}

resource "google_cloud_run_v2_service" "api" {
  name                = "${var.project_name}-api"
  location            = var.region
  deletion_protection = false

  template {
    service_account = google_service_account.api_sa.email

    scaling {
      min_instance_count = 0
      max_instance_count = 2
    }

    containers {
      image = "${var.region}-docker.pkg.dev/${var.project_id}/${google_artifact_registry_repository.api.repository_id}/api:${var.api_image_tag}"
    }
  }

  depends_on = [google_project_service.cloud_run]
}

# Libera chamadas sem autenticação (API pública)
resource "google_cloud_run_v2_service_iam_member" "api_public" {
  name     = google_cloud_run_v2_service.api.name
  location = google_cloud_run_v2_service.api.location
  role     = "roles/run.invoker"
  member   = "allUsers"
}
