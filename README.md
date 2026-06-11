# NotebookLM MCP Docker Service

Docker-only wrapper for running `notebooklm-mcp-cli` as an HTTP MCP server with a browser-based authentication helper.

Auth is stored only in a Docker named volume. Do not commit cookies, exported browser data, `.env` files, or mounted auth directories.

## Start MCP

```bash
docker compose up -d --build notebooklm-mcp
curl http://127.0.0.1:49689/health
```

The MCP endpoint is:

```text
http://127.0.0.1:49689/mcp
```

## Authenticate

Start the browser helper:

```bash
docker compose --profile auth up -d notebooklm-auth
docker compose port notebooklm-auth 7900
```

Open the printed noVNC URL in your browser, sign in to NotebookLM, then watch logs:

```bash
docker compose logs -f notebooklm-auth
```

After successful auth, stop the browser helper:

```bash
docker compose stop notebooklm-auth
```

## Configure Codex

Add this to `~/.codex/config.toml`:

```toml
[mcp_servers.notebooklm]
url = "http://127.0.0.1:49689/mcp"
```

Restart Codex so it reloads MCP servers.

## Configuration

Optional environment variables:

```bash
NOTEBOOKLM_MCP_HOST_PORT=49689
NOTEBOOKLM_MCP_CLI_REF=v0.7.3
NOTEBOOKLM_HL=en
NLM_PROFILE=default
```

The Docker image installs `notebooklm-mcp-cli` from the upstream GitHub tag set by `NOTEBOOKLM_MCP_CLI_REF`.

## Security Notes

- HTTP MCP is bound to `127.0.0.1` by default.
- The MCP server does not provide its own HTTP authentication.
- Keep the port local or protect it with a trusted reverse proxy/VPN.
- Authentication data is stored in the Docker volume `notebooklm-auth`.
- Never commit real cookies, `auth.json`, browser profiles, HAR files, or `.env` files.
