# protego-examples

Code examples from articles published on [protego.me](https://protego.me).

Each directory maps to a specific article. Everything here is production-ready and designed to be copied directly into real environments.

---

## Examples

| Directory | Article | Topic |
|-----------|---------|-------|
| [`azure/auto-tag-resources/`](azure/auto-tag-resources/) | [Auto-Tagging Azure Resources at Creation Time](https://protego.me/blog/azure-auto-tag-event-driven-governance) | Event Grid · Azure Functions · Bicep · Cloud Governance |

---

## Agent Skills

Reusable skills for AI coding agents (Claude Code, Codex, Gemini CLI, and others that support the [agentskills.io](https://agentskills.io) standard).

| Directory | Skill | What it does |
|-----------|-------|-------------|
| [`skills/codex-imagegen-from-claude/`](skills/codex-imagegen-from-claude/) | `codex-imagegen-from-claude` | Generate high-quality product mockup and OG images from Claude Code using Codex's built-in `image_gen` tool (ChatGPT subscription, no API key needed) |

### Installing a skill

```bash
# npx (auto-detects Claude Code, Codex, and other agents)
npx https://raw.githubusercontent.com/idanoh33/protego-examples/master/skills/codex-imagegen-from-claude/install.js
```

---

## Structure

```
azure/          Azure-specific examples
skills/         Agent skills (reusable workflows for AI coding agents)
```

More examples will be added as new articles are published.
