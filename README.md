# claude-code-organizer (Docker)

Docker packaging of [**Claude Code Organizer (CCO)**](https://github.com/mcpware/claude-code-organizer)
(`@mcpware/claude-code-organizer`) — a dashboard to manage all your Claude Code
configuration (memories, skills, MCP servers, rules, hooks, settings) across **global** and
**project** scopes, with a security scanner, context-token budget and duplicate cleanup.

This repo builds and publishes a container image to **GHCR** via a `release-and-build`
GitHub Actions workflow. It does **not** fork the upstream tool — it installs the npm
package into a small `node:22-alpine` image. Credit and license: upstream (MIT).

## Image

```
ghcr.io/marcelofmatos/claude-code-organizer:latest
ghcr.io/marcelofmatos/claude-code-organizer:<major>
ghcr.io/marcelofmatos/claude-code-organizer:<major>.<minor>
ghcr.io/marcelofmatos/claude-code-organizer:<major>.<minor>.<patch>
```

The dashboard listens on port **3847**.

## How CCO discovers your projects (important)

CCO is **HOME-anchored**: it uses `$HOME/.claude` as the global config and enumerates
projects from `$HOME/.claude/projects` + `$HOME/.claude.json`, reading each project by its
**absolute** `repoDir`. To make this work in a container:

- set `HOME` to the path where `.claude` is mounted, and
- mount each project root at the **same absolute path** it has on the host.

Only then does a project (and the "move between global ↔ project scope" feature) work.

## Quick start

```bash
cp .env.example .env      # edit CLAUDE_HOME, HOST_UID/GID, project roots
docker compose up -d
# open http://localhost:3847
```

> **Idle behavior:** CCO exits on its own after ~5 min with no browser (or 30s after the
> last tab closes). The image's entrypoint relaunches it in a loop, so the container stays
> up and the URL responds again within ~2s. Periodic relaunch lines in the logs are normal.

## ⚠️ Security

- `~/.claude.json` (mounted rw) contains your Claude Code **OAuth token**. Keep this
  service **local** — do not expose it to untrusted networks.
- CCO's **Backup Center** can push your config to a GitHub repo. If you enable it, point it
  at a **private** repo and make sure token-bearing files are excluded.
- Mounting project roots rw grants the container write access to those trees.

## Releasing (maintainer)

Actions → **🚀 Release and build** → Run workflow → choose `patch` / `minor` / `major`.
It computes the next SemVer tag, creates a GitHub Release, and builds + pushes the image
to GHCR with `full` / `minor` / `major` / `latest` tags. To bump the bundled CCO version,
edit `ARG CCO_VERSION` in the [Dockerfile](Dockerfile) and cut a new release.

## License

MIT (packaging). Bundled tool `@mcpware/claude-code-organizer` is MIT by mcpware. See
[LICENSE](LICENSE).
