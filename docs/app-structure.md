# App Structure (Client + Server)

This repo contains two small Python components:

## `server/` (MCP server)

Purpose:
- Hosts a FastMCP HTTP server that exposes Spotify + Last.fm tools.
- Runs as a container on Azure Container Apps.

Key files:
- `server/server.py`: FastMCP server implementation.
  - Reads runtime configuration from environment variables:
    - `CLIENT_ID`, `CLIENT_SECRET`, `REFRESH_TOKEN` (Spotify)
    - `LASTFM_API_KEY` (Last.fm)
  - Listens on `0.0.0.0:8080`.
- `server/requirements.txt`: runtime dependencies for the server.
- `server/Dockerfile`: container image definition (exposes port `8080`).

these environment variables are sourced from **Key Vault secrets** via **Managed Identity**

## `client/` (MCP client)

Purpose:
- A simple CLI client that connects to the MCP server and runs tool calls through an LLM agent.

Key files:
- `client/client.py`: interactive CLI loop.
  - Connects to the MCP server using:
    - `MCP_URL` (base URL of the deployed Container App)
  - Uses a model via:
    - `GOOGLE_API_KEY` (for the current Gemini based LangChain setup)
- `client/requirements.txt`: client dependencies.

Run locally (example):

```bash
export MCP_URL="$(terraform -chdir=infra output -raw container_app_url)"
export GOOGLE_API_KEY="..."

cd client
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
python client.py
```

