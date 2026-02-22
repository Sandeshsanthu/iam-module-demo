terraform {
  required_version = ">= 1.5.0"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 5.0"
    }
  }
}

resource "google_service_account" "this" {
  project      = var.project_id
  account_id   = var.account_id
  display_name = coalesce(var.display_name, var.account_id)
}

locals {
  do_bucket_grants = var.bucket_name != null && length(var.bucket_roles) > 0

  # If you pass "app/demo", we normalize to "app/demo/"
  normalized_prefix = (
    var.object_prefix == null ? null :
    (endswith(var.object_prefix, "/") ? var.object_prefix : "${var.object_prefix}/")
  )

  # IAM Condition expression to scope to a prefix (optional)
  condition_expression = (
    local.normalized_prefix == null ? null :
    "resource.name.startsWith(\"projects/_/buckets/${var.bucket_name}/objects/${local.normalized_prefix}\")"
  )
}

resource "google_storage_bucket_iam_member" "bucket_roles" {
  for_each = local.do_bucket_grants ? toset(var.bucket_roles) : toset([])

  bucket = var.bucket_name
  role   = each.value
  member = "serviceAccount:${google_service_account.this.email}"

  dynamic "condition" {
    for_each = local.condition_expression == null ? [] : [local.condition_expression]
    content {
      title       = "LimitToPrefix"
      description = "Restrict access to objects under a specific prefix"
      expression  = condition.value
    }
  }
}