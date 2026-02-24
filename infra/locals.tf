/*
Computed values derived from variables.
*/

locals {
  tags = {
    application = var.project_name
    environment = var.environment
    owner       = var.owner
  }

  name_prefix = "${var.project_name}-${var.environment}"

  # Azure Container Registry name rules:
  # - lowercase letters and numbers only
  # - 5-50 characters
  acr_name = substr(
    lower(replace("acr${local.name_prefix}${random_string.suffix.result}", "-", "")),
    0,
    50
  )
}
