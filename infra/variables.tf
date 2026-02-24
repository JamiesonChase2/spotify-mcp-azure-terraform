/*
Input variables for this repo.
- Sensitive values are marked `sensitive = true` so they don’t print in Terraform output.
*/

variable "project_name" {
  type        = string
  description = "Project identifier used for naming and the application tag."
  default     = "spotify-mcp-ops-ready"
}

variable "environment" {
  type        = string
  description = "Environment label for naming/tags (dev/test/prod)."
  default     = "dev"
}

variable "location" {
  type        = string
  description = "Azure region for regional resources."
  default     = "eastus"
}

variable "allowed_locations" {
  type        = list(string)
  description = "Allowed Azure regions (match your subscription policy)."
  default     = ["eastus", "westus3", "southcentralus", "mexicocentral", "norwayeast"]
}

variable "owner" {
  type        = string
  description = "Owner tag value (name or email)."
}

variable "alert_email" {
  type        = string
  description = "Email for operational and budget notifications."
}

variable "spotify_client_id" {
  type        = string
  description = "Spotify OAuth client id."
  sensitive   = true
}

variable "spotify_client_secret" {
  type        = string
  description = "Spotify OAuth client secret."
  sensitive   = true
}

variable "spotify_refresh_token" {
  type        = string
  description = "Spotify refresh token (with required scopes)."
  sensitive   = true
}

variable "lastfm_api_key" {
  type        = string
  description = "Last.fm API key."
  sensitive   = true
}

variable "image_tag" {
  type        = string
  description = "Container image tag to deploy from ACR."
  default     = "1"
}
