/*
Key Vault + RBAC.

- Keeps API keys/tokens out of code, container env files, and Terraform state output.
- Managed Identity reads secrets at runtime (least privilege).
*/

data "azurerm_client_config" "current" {}

locals {
  # Key Vault naming is strict: 3-24 chars, alphanumerics only.
  kv_name = substr(
    lower(replace("kv${local.name_prefix}${random_string.suffix.result}", "-", "")),
    0,
    24
  )
}

resource "azurerm_key_vault" "main" {
  name                       = local.kv_name
  location                   = azurerm_resource_group.main.location
  resource_group_name        = azurerm_resource_group.main.name
  tenant_id                  = data.azurerm_client_config.current.tenant_id
  sku_name                   = "standard"
  enable_rbac_authorization  = true
  soft_delete_retention_days = 7

  tags = local.tags
}

# You (the current Terraform identity) can create/update secrets
resource "azurerm_role_assignment" "kv_secrets_officer_me" {
  scope                = azurerm_key_vault.main.id
  role_definition_name = "Key Vault Secrets Officer"
  principal_id         = data.azurerm_client_config.current.object_id
}

# The Container App identity can READ secrets (runtime)
resource "azurerm_role_assignment" "kv_secrets_user_app" {
  scope                = azurerm_key_vault.main.id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = azurerm_user_assigned_identity.containerapp.principal_id
}
