/*
Base Azure platform resources for running the MCP server on Azure Container Apps.

Creates:
- Resource Group (scope boundary for policies/budget later)
- Log Analytics Workspace (central log)
- Container Apps Environment (wired to Log Analytics)
*/

resource "random_string" "suffix" {
  # Used to avoid name collisions and keep resource names unique.
  length  = 6
  lower   = true
  upper   = false
  numeric = true
  special = false
}

resource "azurerm_resource_group" "main" {
  # Resource Group is the top-level container for this project.
  name     = "rg-${local.name_prefix}-${random_string.suffix.result}"
  location = var.location
  tags     = local.tags

  lifecycle {
    precondition {
      # Fail fast if your subscription restricts deployable regions.
      condition     = contains(var.allowed_locations, var.location)
      error_message = "location must be included in allowed_locations."
    }
  }
}

resource "azurerm_log_analytics_workspace" "main" {
  # Central place to query logs (KQL) for ops verification.
  name                = "law-${local.name_prefix}-${random_string.suffix.result}"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  sku                 = "PerGB2018"
  retention_in_days   = 30
  tags                = local.tags
}

resource "azurerm_container_app_environment" "main" {
  # Container Apps Environment that hosts one or more Container Apps.
  name                = "cae-${local.name_prefix}-${random_string.suffix.result}"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name

  # Connecting the environment to Log Analytics enables centralized logging.
  log_analytics_workspace_id = azurerm_log_analytics_workspace.main.id

  tags = local.tags
}
