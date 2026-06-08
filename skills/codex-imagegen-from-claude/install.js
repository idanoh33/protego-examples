#!/usr/bin/env node
/**
 * Installer for the codex-imagegen-from-claude agent skill.
 *
 * Usage:
 *   npx https://raw.githubusercontent.com/idanoh33/protego-examples/master/skills/codex-imagegen-from-claude/install.js
 */

const https = require('https')
const fs = require('fs')
const path = require('path')
const os = require('os')

const SKILL_NAME = 'codex-imagegen-from-claude'
const BASE_URL = 'https://raw.githubusercontent.com/idanoh33/protego-examples/master/skills/codex-imagegen-from-claude'
const FILES = ['SKILL.md']

const AGENT_DIRS = [
  { name: 'Claude Code', path: path.join(os.homedir(), '.claude', 'skills') },
  { name: 'Codex',       path: path.join(os.homedir(), '.codex', 'skills') },
  { name: 'Agents',      path: path.join(os.homedir(), '.agents', 'skills') },
]

function fetch(url) {
  return new Promise((resolve, reject) => {
    https.get(url, res => {
      if (res.statusCode === 301 || res.statusCode === 302) {
        return fetch(res.headers.location).then(resolve).catch(reject)
      }
      if (res.statusCode !== 200) {
        return reject(new Error(`HTTP ${res.statusCode} for ${url}`))
      }
      const chunks = []
      res.on('data', c => chunks.push(c))
      res.on('end', () => resolve(Buffer.concat(chunks)))
      res.on('error', reject)
    }).on('error', reject)
  })
}

function dirExists(p) {
  try { return fs.statSync(p).isDirectory() } catch { return false }
}

async function install() {
  console.log(`\n🔧  Installing skill: ${SKILL_NAME}\n`)

  const targets = AGENT_DIRS.filter(d => dirExists(path.dirname(d.path)))

  if (targets.length === 0) {
    console.error('❌  No supported agent skills directory found.')
    console.error('    Expected one of:')
    AGENT_DIRS.forEach(d => console.error(`      ${d.path}`))
    console.error('\n    Install Claude Code or Codex CLI first, then re-run.\n')
    process.exit(1)
  }

  // Download files once
  const downloaded = {}
  for (const file of FILES) {
    process.stdout.write(`   Downloading ${file} ... `)
    downloaded[file] = await fetch(`${BASE_URL}/${file}`)
    console.log('✓')
  }

  // Write to each detected agent directory
  for (const target of targets) {
    const skillDir = path.join(target.path, SKILL_NAME)
    fs.mkdirSync(skillDir, { recursive: true })

    for (const file of FILES) {
      fs.writeFileSync(path.join(skillDir, file), downloaded[file])
    }

    console.log(`\n✅  Installed for ${target.name}`)
    console.log(`    → ${skillDir}`)
  }

  console.log(`
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  Skill installed: ${SKILL_NAME}
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  Start a new Claude Code session and say:
  "generate an image for [your article or tool]"

  The skill will automatically:
  1. Read your source code for real UI details
  2. Craft an accurate image prompt
  3. Generate via Codex (uses your ChatGPT subscription)

  Requirements:
  • Codex CLI installed: npm install -g @openai/codex
  • Logged in:           codex login
  • ChatGPT subscription: Plus / Pro / Business / Edu

  More info: https://github.com/idanoh33/protego-examples/tree/master/skills/codex-imagegen-from-claude
`)
}

install().catch(err => {
  console.error('\n❌  Install failed:', err.message)
  process.exit(1)
})
