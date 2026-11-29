resource "google_storage_bucket" "healthier-swap" {
  name          = "${var.project_id}-healthier-swap-bucket"
  location      = var.region
  force_destroy = true

  labels = {
    environment = var.environment
    managed_by  = "terraform"
  }

}
