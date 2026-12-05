resource "google_storage_bucket" "healthier-swap" {
  name          = "${var.project_id}-healthier-swap-bucket"
  location      = var.region
  force_destroy = true

  labels = {
    environment = var.environment
    managed_by  = "terraform"
  }

  lifecycle_rule {
    condition {
      age = 7 # Idade do arquivo em dias
    }
    action {
      type = "Delete"
    }
  }
}
