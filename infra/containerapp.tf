/*
The public-facing Azure Container App running the MCP server.

- Pulls image from ACR using Managed Identity
- Loads secrets from Key Vault using Managed Identity
*/

resource "azurerm_container_app" "main" {
  # Container App names must be <= 32 chars; keep it short and stable.
  name                         = "ca-spotify-mcp-${var.environment}-${random_string.suffix.result}"
  resource_group_name          = azurerm_resource_group.main.name
  container_app_environment_id = azurerm_container_app_environment.main.id
  revision_mode                = "Single"
  tags                         = local.tags

  identity {
    type         = "UserAssigned"
    identity_ids = [azurerm_user_assigned_identity.containerapp.id]
  }

  registry {
    # Use the Managed Identity (AcrPull) to authenticate to ACR.
    server   = azurerm_container_registry.main.login_server
    identity = azurerm_user_assigned_identity.containerapp.id
  }

  # Key Vault-backed secrets (fetched using the Managed Identity above)
  secret {
    name                = "client-id"
    identity            = azurerm_user_assigned_identity.containerapp.id
    key_vault_secret_id = azurerm_key_vault_secret.spotify_client_id.versionless_id
  }

  secret {
    name                = "client-secret"
    identity            = azurerm_user_assigned_identity.containerapp.id
    key_vault_secret_id = azurerm_key_vault_secret.spotify_client_secret.versionless_id
  }

  secret {
    name                = "refresh-token"
    identity            = azurerm_user_assigned_identity.containerapp.id
    key_vault_secret_id = azurerm_key_vault_secret.spotify_refresh_token.versionless_id
  }

  secret {
    name                = "lastfm-api-key"
    identity            = azurerm_user_assigned_identity.containerapp.id
    key_vault_secret_id = azurerm_key_vault_secret.lastfm_api_key.versionless_id
  }

  ingress {
    # Public HTTP(S) endpoint. Azure provides TLS; we disallow insecure connections.
    external_enabled           = true
    target_port                = 8080
    transport                  = "http"
    allow_insecure_connections = false

    traffic_weight {
      latest_revision = true
      percentage      = 100
    }
  }

  template {
    # Keep scaling simple for this demo repo (0-1 replicas).
    min_replicas = 0
    max_replicas = 1

    container {
      name   = "server"
      image  = "${azurerm_container_registry.main.login_server}/spotify-mcp:${var.image_tag}"
      cpu    = 0.25
      memory = "0.5Gi"

      # Map Key Vault-backed secrets into the env vars expected by server/server.py.
      env {
        name        = "CLIENT_ID"
        secret_name = "client-id"
      }

      env {
        name        = "CLIENT_SECRET"
        secret_name = "client-secret"
      }

      env {
        name        = "REFRESH_TOKEN"
        secret_name = "refresh-token"
      }

      env {
        name        = "LASTFM_API_KEY"
        secret_name = "lastfm-api-key"
      }
    }
  }
}
