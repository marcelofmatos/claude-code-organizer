# Claude Code Organizer (CCO) — Docker packaging of @mcpware/claude-code-organizer
# Upstream (MIT): https://github.com/mcpware/claude-code-organizer
ARG NODE_TAG=22-alpine
FROM node:${NODE_TAG}

# Upstream npm package version baked into the image
ARG CCO_VERSION=0.18.2
# Release/image version, injected by CI (surfaced as OCI label + env)
ARG APP_VERSION=dev

# git = used by CCO's optional Backup Center; tini = clean signal handling (PID 1)
RUN apk add --no-cache git tini \
 && npm install -g @mcpware/claude-code-organizer@${CCO_VERSION} \
 && npm cache clean --force

COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

ENV CCO_PORT=3847 \
    APP_VERSION=${APP_VERSION} \
    CCO_VERSION=${CCO_VERSION}
EXPOSE 3847

LABEL org.opencontainers.image.title="Claude Code Organizer (Docker)" \
      org.opencontainers.image.description="Dockerized @mcpware/claude-code-organizer — manage Claude Code config across global and project scopes" \
      org.opencontainers.image.source="https://github.com/marcelofmatos/claude-code-organizer" \
      org.opencontainers.image.licenses="MIT"

ENTRYPOINT ["/sbin/tini", "--", "/usr/local/bin/entrypoint.sh"]
