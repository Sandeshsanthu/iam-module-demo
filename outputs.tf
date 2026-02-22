output "minimal_sa" {
  value = module.sa_minimal.service_account_email
}

output "gcs_reader_sa" {
  value = module.sa_gcs_reader_prefix.service_account_email
}