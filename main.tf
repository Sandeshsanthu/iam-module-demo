terraform {
  required_version = ">= 1.5.0"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 5.0"
    }
  }
}

provider "google" {
  project = var.project_id
  region  = "us-central1"
}

variable "project_id" {
  type = string
}

variable "bucket_name" {
  type = string
}

# 1) Least privilege default: service account only (no permissions)
module "sa_minimal" {
  source     = "./modules/gcs_sa_least_priv"
  project_id = var.project_id
  account_id = "demo-minimal"
}

# 2) Explicit bucket permissions, scoped to objects under app/demo/
module "sa_gcs_reader_prefix" {
  source     = "./modules/gcs_sa_least_priv"
  project_id = var.project_id
  account_id = "demo-gcs-reader"

  bucket_name  = var.bucket_name
  bucket_roles = ["roles/storage.objectViewer"]
  object_prefix = "app/demo/"
}