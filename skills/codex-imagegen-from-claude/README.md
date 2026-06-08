# codex-imagegen-from-claude

Generate high-quality product mockup and OG images from Claude Code using Codex's built-in `image_gen` tool — authenticated via your ChatGPT subscription, no `OPENAI_API_KEY` required.

---

## The problem this solves

When you ask an AI agent to "generate an image for my tool", you usually get a generic dark card with four bullet points. The reason is simple: the agent guesses what your product looks like instead of reading the actual code.

This skill teaches Claude Code to do what Codex does natively — **read the source first, then prompt**. The result is an image that shows real UI text, real colors, real feature names, and the tool in action rather than an empty state.

**Before** — generic prompt (no code read):

![generic image](assets/before.png)

**After** — code-informed prompt (read page.tsx first):

![accurate image](assets/after.png)

> Both generated with the exact same one-line request: *"generate an image for the vulnerability scanner tool"*. The difference is entirely in the workflow.

---

## How it works

Codex CLI has a built-in `image_gen` tool that calls ChatGPT's internal image generation endpoint (`gpt-image-2`). It authenticates via the OAuth token stored in `~/.codex/auth.json` when you run `codex login` — the same session used by the Codex desktop app and CLI.

Claude Code doesn't have this tool natively. But it can invoke Codex non-interactively:

```bash
codex exec --full-auto -C /your/project \
  'Use $imagegen to generate ... Save as public/image.png'
```

This runs a full Codex agent session in headless mode. Codex handles the image generation, saves the file to `~/.codex/generated_images/`, copies it to your project, and resizes it to exact dimensions.

**Auth flow:**
```
Claude Code
    └─► codex exec --full-auto
            └─► ~/.codex/auth.json  (ChatGPT OAuth token)
                    └─► chatgpt.com/backend-api/codex/responses
                            └─► gpt-image-2  (your subscription quota)
```

No `OPENAI_API_KEY`. No API billing. Uses your ChatGPT subscription.

---

## Dependencies

| Dependency | Version | Required | Notes |
|---|---|---|---|
| [Codex CLI](https://github.com/openai/codex) | Latest | Yes | `npm install -g @openai/codex` |
| ChatGPT subscription | Plus / Pro / Business / Edu | Yes | Free plan does not include image generation |
| `sips` | Built-in | macOS only | Used by Codex to resize images. On Linux, Codex uses `convert` (ImageMagick) |
| Claude Code | Latest | Yes | The agent that runs this skill |

### Install Codex CLI

```bash
npm install -g @openai/codex
# or
brew install codex
```

### Log in

```bash
codex login
```

This opens a browser, authenticates with your OpenAI/ChatGPT account, and writes the token to `~/.codex/auth.json`. You only need to do this once.

---

## Install the skill

### Option 1 — npx (recommended)

```bash
npx https://raw.githubusercontent.com/idanoh33/protego-examples/master/skills/codex-imagegen-from-claude/install.js
```

The installer automatically detects which agent skill directories exist on your machine (`~/.claude/skills/`, `~/.codex/skills/`, `~/.agents/skills/`) and installs into all of them.

### Option 2 — manual

```bash
# Clone this repo
git clone https://github.com/idanoh33/protego-examples.git

# Install for Claude Code
cp -r protego-examples/skills/codex-imagegen-from-claude/ ~/.claude/skills/

# Install for Codex (optional)
cp -r protego-examples/skills/codex-imagegen-from-claude/ ~/.codex/skills/
```

Claude Code discovers skills automatically at startup — no configuration needed.

To verify it loaded, start a new Claude Code session and check that `codex-imagegen-from-claude` appears in the available skills list.

---

## Usage

Once installed, just ask naturally:

> "Generate an image for the [article/tool/feature]"
> "Create an OG image for the DNS lookup tool"
> "Make a social preview for this article"

Claude Code will:
1. Invoke the skill automatically
2. Read the relevant source file (`page.tsx`, article content, etc.)
3. Extract real text, colors, UI structure, and feature names
4. Build a detailed, accurate prompt
5. Run `codex exec --full-auto` to generate via Codex
6. Save and resize the image to `1216x640`
7. Show you the result inline

### Example session

```
You: generate an image for the vulnerability scanner tool

Claude: [reads app/tools/vulnerability-scanner/page.tsx]
        [extracts: scan steps, color values #1D4ED8/#172554, grade system, finding labels]
        [runs codex exec with accurate prompt]
        [saves to public/vulnerability-scanner-og.png]
        [shows image inline]
```

---

## Output

Generated images are saved to your project at the path you specify. Default naming conventions:

| Asset type | Path |
|---|---|
| Tool OG image | `public/[tool-slug]-og.png` |
| Article OG image | `public/articles/[slug]-og.png` |
| Social post | `public/social/[slug]-social.png` |

**Default size:** `1216x640` (standard OG / Open Graph format, multiples of 16 for `gpt-image-2` compatibility)

---

## Quota

Image generation uses your ChatGPT subscription's shared quota (same pool as the web app and Codex desktop). As of 2026:

- **Plus / Pro:** generous daily limits, shared with web app usage
- **Business / Edu:** same as Pro
- **Free:** image generation not available

One image generation = roughly 3-5x the tokens of a normal Codex turn. Avoid running batches of 10+ images per minute.

---

## Troubleshooting

**`No authorization provided` error**
Run `codex login` to refresh your session. The token in `~/.codex/auth.json` may have expired.

**`Billing hard limit has been reached` error**
This is your `OPENAI_API_KEY` account's limit — not your ChatGPT subscription. The skill uses Codex (subscription), not the API key. Make sure you're running `codex exec`, not a Python script calling the OpenAI SDK.

**Image saves but looks generic**
The source file wasn't read before prompting. Check that the skill is loaded and that Claude Code is reading the actual `page.tsx` or article content before generating.

**`sips` not found (Linux)**
Codex falls back to `convert` from ImageMagick. Install it with `apt install imagemagick` or `yum install ImageMagick`.

---

## Based on

This skill builds on the official [imagegen skill](https://github.com/openai/codex/tree/main/codex-rs/skills/src/assets/samples/imagegen) from the Codex repository, which documents the full `image_gen` tool API including CLI fallback mode, transparent image support, and prompt structure.

---

## Validate this skill

Before installing any agent skill, it is worth checking it for safety issues. You can scan this skill (or any other) at:

**[protego.me/tools/skill-validator](https://protego.me/tools/skill-validator)**

The tool checks for prompt injection, jailbreak patterns, malicious scripts, hardcoded secrets, and agentskills.io spec compliance. Free, no login needed.

---

## About

Published by [Protego](https://protego.me) — a cybersecurity blog covering cloud security, zero trust, and AI threat modeling.

This skill was developed while building the [Free Web Vulnerability Scanner](https://protego.me/tools/vulnerability-scanner) and generating social preview images for new articles. The workflow here is what we use in production.
