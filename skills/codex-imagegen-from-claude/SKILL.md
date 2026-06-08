---
name: codex-imagegen-from-claude
description: Use when asked to generate, create, or make any image, photo, illustration, OG preview, social card, banner, mockup, or visual asset. Works for any project type. Triggers on phrases like "generate an image", "create an image for", "make a visual", "generate a screenshot mockup". Do NOT use for code changes or non-image tasks.
---

# Generate Images via Codex from Claude Code

Generate any image using Codex's built-in `image_gen` tool (backed by `gpt-image-2`) by running `codex exec --full-auto` from Claude Code. Uses your ChatGPT subscription — no `OPENAI_API_KEY` needed.

## Why this works

Codex CLI's `image_gen` tool calls ChatGPT's internal image endpoint, authenticated via the OAuth token in `~/.codex/auth.json`. This means:

- No API billing — uses your Plus/Pro/Business plan quota
- Access to `gpt-image-2`, the same model used in ChatGPT
- Works even if your `OPENAI_API_KEY` account has hit its spending limit
- Claude Code invokes it non-interactively via `codex exec --full-auto`

## Prerequisites

1. **Codex CLI installed**: `npm install -g @openai/codex`
2. **Logged in**: `codex login` — creates `~/.codex/auth.json`
3. **ChatGPT subscription**: Plus, Pro, Business, or Edu (Free plan does not include image generation)

## Core principle

**Read the relevant source first. Never guess.**

The quality gap between a generic image and an accurate one is entirely about context. Before writing a prompt, read whatever is relevant: the page component, the design system, the brand guide, the article content. Extract real text, real colors, real UI structure.

| What to extract | Why it matters |
|---|---|
| Exact heading and button text | Appears verbatim in the image |
| Real brand color hex values | Use actual values, not approximations |
| Real feature/step/check names | Shows the product accurately |
| Layout structure | Two-column, tabs, card grid, etc. |
| UI state to show | Mid-use with results is more compelling than empty state |

## Workflow

### 1. Identify what to read

| Generating | Read |
|---|---|
| Product / tool screenshot mockup | The page component (`page.tsx`, `.vue`, etc.) |
| Blog / article OG image | The article content or CMS entry |
| Feature illustration | The component or spec doc |
| Social card / banner | Design tokens, brand guide, or existing copy |
| Standalone illustration | Ask user for key visual details |

### 2. Build the prompt

For a product screenshot mockup or OG image (1216x640):

```
LEFT PANEL (~38% width, brand gradient):
- Logo + site name
- Large bold headline: "[exact title from source]"
- Subtext: "[real tagline from source]"
- Relevant icon or badge

RIGHT PANEL (~62% width, light background):
- [Real UI: exact button labels, input placeholders]
- [Real output: step names, result cards, labels from source]
- [Real data: realistic values]

Style: clean product mockup, professional, sharp.
Size: 1216x640
```

For other types (illustration, banner, social post) — describe subject, style, composition, colors, and verbatim text.

Rules:
- Use exact text from source — no paraphrasing
- Show things **in action** — not empty states
- Size defaults to 1216x640 unless specified otherwise

### 3. Generate via `codex exec`

```bash
codex exec --full-auto -C /path/to/your/project \
  'Use $imagegen to generate a 1216x640 [your full prompt]. Save as [output/filename.png]'
```

For standalone images with no project directory:
```bash
codex exec --full-auto --skip-git-repo-check \
  'Use $imagegen to generate [prompt]. Save as ~/Desktop/[filename.png]'
```

Codex generates at native resolution (~1729x910), copies to your path, and resizes with `sips` (macOS) or `convert` (Linux).

### 4. Verify

Read the saved PNG to confirm it looks right. If off, make one targeted change — don't rewrite the whole prompt.

## Common mistakes

| Mistake | Fix |
|---|---|
| Prompting without reading source | Read first — real text/colors/layout beats guesswork |
| Inventing UI elements | Extract from code or ask the user |
| Showing empty/idle state | Show the thing in use — mid-scan, results visible |
| Skipping verification | Always `Read` the PNG after generation |
| Using `OPENAI_API_KEY` | Not needed — Codex uses `~/.codex/auth.json` |

## Related

- [OpenAI Codex CLI](https://github.com/openai/codex)
- [imagegen skill](https://github.com/openai/codex/tree/main/codex-rs/skills/src/assets/samples/imagegen) — the official Codex image generation skill this builds on
- [agentskills.io](https://agentskills.io) — open standard for agent skills
