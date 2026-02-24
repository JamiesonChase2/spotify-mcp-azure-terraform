/*
Identity + permissions for the Container App.

Creates:
- A User Assigned Managed Identity for the Container App
- AcrPull permission so the app can pull images from ACR without credentials
*/

resource "azurerm_user_assigned_identity" "containerapp" {
  name                = "id-${local.name_prefix}-${random_string.suffix.result}"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  tags                = local.tags
}

resource "azurerm_role_assignment" "acr_pull" {
  # Least privilege: only allow pulling images (not push/admin).
  scope                = azurerm_container_registry.main.id
  role_definition_name = "AcrPull"
  principal_id         = azurerm_user_assigned_identity.containerapp.principal_id
}
