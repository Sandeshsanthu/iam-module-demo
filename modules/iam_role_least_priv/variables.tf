variable "project_id" {
  type        = string
  description = "GCP project id where the service account is created."
}

variable "account_id" {
  type        = string
  description = "Service account id (name part), e.g., 'demo-app'."
}

variable "display_name" {
  type        = string
  description = "Service account display name."
  default     = null
}

variable "bucket_name" {
  type        = string
  description = "Optional: bucket name to grant access to. If null, no bucket permissions are granted."
  default     = null
}

variable "bucket_roles" {
  type        = list(string)
  description = "Optional: IAM roles to grant on the bucket (e.g., roles/storage.objectViewer). Default is none."
  default     = []

  validation {
    condition = alltrue([
      for r in var.bucket_roles : !contains(["roles/owner", "roles/editor", "roles/viewer", "roles/storage.admin"], r)
    ])
    error_message = "bucket_roles cannot include primitive/admin roles (owner/editor/viewer/storage.admin)."
  }
}

variable "object_prefix" {
  type        = string
  description = "Optional: restrict access to objects under this prefix (e.g., 'app/demo/'). Requires bucket_name."
  default     = null
}