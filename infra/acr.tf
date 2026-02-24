/*
Azure Container Registry (ACR).

Why:
- Stores the container image used by Azure Container Apps.
- Combined with Managed Identity + AcrPull, avoids storing registry passwords.
*/

resource "azurerm_container_registry" "main" {
  name                = local.acr_name
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location

  sku           = "Basic"
  admin_enabled = false

  tags = local.tags
}
