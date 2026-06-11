FROM python:3.11-slim

ARG NOTEBOOKLM_MCP_CLI_REF=v0.7.3

ENV PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    DISPLAY=:99 \
    NOTEBOOKLM_MCP_TRANSPORT=http \
    NOTEBOOKLM_MCP_HOST=0.0.0.0 \
    NOTEBOOKLM_MCP_PORT=8000

WORKDIR /app

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    chromium \
    dumb-init \
    fonts-liberation \
    git \
    novnc \
    websockify \
    x11vnc \
    xvfb \
    && rm -rf /var/lib/apt/lists/*

RUN pip install "notebooklm-mcp-cli @ git+https://github.com/jacob-bd/notebooklm-mcp-cli.git@${NOTEBOOKLM_MCP_CLI_REF}"

COPY docker ./docker
RUN chmod +x /app/docker/*.sh

EXPOSE 8000 7900

ENTRYPOINT ["/usr/bin/dumb-init", "--"]
CMD ["notebooklm-mcp", "--transport", "http", "--host", "0.0.0.0", "--port", "8000"]
