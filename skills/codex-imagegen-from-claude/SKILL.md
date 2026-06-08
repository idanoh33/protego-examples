---
name: codex-imagegen-from-claude
description: Use when asked to generate an image, OG image, social preview, or visual asset for any article, tool page, or blog post. Triggers on phrases like "generate an image for", "create an image for", "make an image for [article/tool/post]". Do NOT use for code changes, UI edits, or non-image tasks.
---

# Generate Images via Codex from Claude Code

Generate high-quality product mockup and OG images using Codex's built-in `image_gen` tool, invoked directly from Claude Code via `codex exec`.

## Why this works

Codex CLI's `image_gen` tool is authenticated via your **ChatGPT subscription** (`~/.codex/auth.json`), not an `OPENAI_API_KEY`. This means:

- No API billing — uses your Plus/Pro/Business plan quota
- Access to `gpt-image-2`, the same model used in ChatGPT
- Works even if your `OPENAI_API_KEY` account has hit its spending limit
- Claude Code invokes it non-interactively via `codex exec --full-auto`

## Prerequisites

1. **Codex CLI installed**: `npm install -g @openai/codex` (or `brew install codex`)
2. **Logged in**: `codex login` — creates `~/.codex/auth.json` with your ChatGPT OAuth token
3. **ChatGPT subscription**: Plus, Pro, Business, or Edu (Free plan does not include image generation)

## Core principle

**Read the source first. Never guess.**

The single biggest quality difference between a good image and a generic one is context. Before writing a prompt, read the relevant source file and extract:

| What to extract | Why it matters |
|---|---|
| Exact heading and button text | Appears verbatim — no paraphrasing |
| Real brand color hex values | Use actual values from CSS/Tailwind, not approximations |
| Real feature/step/check names | Shows the tool accurately, not an approximation |
| Layout structure | Two-column, tabs, card grid, grade circle, etc. |
| UI state to show | Mid-use with results is more compelling than an empty state |

## Workflow

### 1. Read the relevant source file

```
# For a tool/feature page
Read app/tools/[tool-name]/page.tsx

# For a blog article
Read lib/articles.ts  (or your CMS content)

# For a component
Read components/[component-name].tsx
```

Extract real text, colors, step names, labels — everything that will appear in the image.

### 2. Build the prompt

Structure for a 1216x640 OG / social preview image:

```
LEFT PANEL (~38% width, brand color gradient):
- Logo + site name top left
- Large bold headline: "[exact title from source]"
- Subtext: "[real tagline/subtitle from source]"
- Relevant icon or badge

RIGHT PANEL (~62% width, white/light background):
- Browser chrome bar (3 dots + title)
- [Real UI: input fields, buttons, toggles — from actual source]
- [Real output: step names, result cards, severity labels — from actual source]
- [Real data: grade, score, counts — realistic values]

Style: clean SaaS product screenshot mockup, professional, sharp.
Size: 1216x640
```

Rules:
- Use exact text from the source — no paraphrasing
- Show the tool **in action** (mid-scan, results visible) — not an empty state
- A grade "B" with findings is more interesting than a perfect "A+"

### 3. Generate via `codex exec`

```bash
codex exec --full-auto -C /path/to/your/project \
  'Use $imagegen to generate a 1216x640 [your full prompt]. Save as public/[filename].png'
```

`--full-auto` runs without confirmation prompts. Codex will:
1. Call `image_gen` with your prompt (generates at ~1729x910 natively)
2. Find the PNG in `~/.codex/generated_images/`
3. Copy it to the path you specified
4. Resize to exact dimensions using `sips` (macOS) or `convert` (Linux)

### 4. Verify the result

After generation, read the saved PNG to confirm the image matches expectations before using it:

```
Read public/[filename].png
```

If it's off, iterate with a single targeted change — don't rewrite the whole prompt.

## Example

Generating an OG image for a web security scanner tool, after reading the page source:

```bash
codex exec --full-auto -C /path/to/project \
'Use $imagegen to generate a 1216x640 social media OG image for a free website vulnerability scanner tool.

LEFT PANEL (dark navy-to-blue gradient, ~38% width):
- Logo + "YourSite.com" top left in white
- Large bold white headline: "Website Vulnerability Scanner"
- Subtext: "Headers · SSL · Cookies · DNS · WAF" in light blue
- "Free · No login required" badge with green dot

RIGHT PANEL (white background, ~62% width):
- Browser chrome: 3 colored dots + "Security Scanner" title bar
- URL input: "https://example.com" with blue "Scan Now" button
- Scan progress steps with green checkmarks:
  ✓ Connecting to server
  ✓ Analyzing 9 security headers
  ✓ Checking SSL/TLS & HTTP redirect
  ✓ Detecting WAF/CDN & security.txt
  ● Generating security report (blue pulsing)
- Result card: grade circle "B" in lime-green, "Score: 74/100"
- Finding rows: red "CRITICAL · Missing Content-Security-Policy", orange "HIGH · Deprecated TLS 1.1"

Style: clean SaaS product screenshot mockup, professional, sharp.
Save as public/scanner-og.png'
```

## File naming

| Asset type | Pattern |
|---|---|
| Tool OG image | `public/[tool-slug]-og.png` |
| Article OG image | `public/articles/[slug]-og.png` |
| Social post | `public/social/[slug]-social.png` |

## Common mistakes

| Mistake | Fix |
|---|---|
| Prompt before reading source | Always read first — real names, real colors, real layout |
| Inventing UI elements | Pull step names, labels, and categories directly from the code |
| Showing empty state | Show the tool in action with realistic results |
| Skipping verification | Always `Read` the PNG after generation |
| Using `OPENAI_API_KEY` | Not needed — Codex uses `~/.codex/auth.json` (ChatGPT subscription) |

## Related

- [OpenAI Codex CLI](https://github.com/openai/codex)
- [imagegen skill](https://github.com/openai/codex/tree/main/codex-rs/skills/src/assets/samples/imagegen) — the official Codex image generation skill this builds on
- [agentskills.io](https://agentskills.io) — open standard for agent skills
