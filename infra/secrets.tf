/*
Key Vault secrets created and managed by Terraform.

Important:
- Values come from variables marked sensitive.
- Store the actual values in `infra/terraform.tfvars` or in `TF_VAR_...` env vars.
*/

resource "azurerm_key_vault_secret" "spotify_client_id" {
  # These names are referenced in the Container App as environment variables.
  name         = "CLIENT-ID"
  value        = var.spotify_client_id
  key_vault_id = azurerm_key_vault.main.id
}

resource "azurerm_key_vault_secret" "spotify_client_secret" {
  name         = "CLIENT-SECRET"
  value        = var.spotify_client_secret
  key_vault_id = azurerm_key_vault.main.id
}

resource "azurerm_key_vault_secret" "spotify_refresh_token" {
  name         = "REFRESH-TOKEN"
  value        = var.spotify_refresh_token
  key_vault_id = azurerm_key_vault.main.id
}

resource "azurerm_key_vault_secret" "lastfm_api_key" {
  name         = "LASTFM-API-KEY"
  value        = var.lastfm_api_key
  key_vault_id = azurerm_key_vault.main.id
}
