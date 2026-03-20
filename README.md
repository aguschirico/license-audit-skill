# license-audit

A Claude Code skill for auditing npm dependency licenses, WASM binaries, and supply chain risks. Zero external dependencies — uses only `pnpm`, `jq`, `find`, and `grep`.

## What it checks

1. **Copyleft licenses** (GPL, AGPL, SSPL) in production dependencies
2. **Missing licenses** (no `license` field or `UNLICENSED`)
3. **WASM binaries** that may have different licenses than their npm wrapper
4. **Postinstall scripts** that download external binaries

## Quick start

### As a standalone script

```bash
git clone https://github.com/aguschirico/license-audit-skill.git
cd your-project
bash ../license-audit-skill/scripts/license-audit.sh
```

### As a Claude Code skill

Copy the skill into your project:

```bash
cp -r license-audit-skill ~/.claude/skills/license-audit
```

Or reference it from your `.claude/CLAUDE.md`:

```markdown
- Read `path/to/license-audit/SKILL.md` when installing packages or auditing licenses.
```

### As a Claude Code hook

Add to `.claude/settings.json` for automatic checks after every package install:

```json
{
  "hooks": {
    "PostToolUse": [
      {
        "matcher": "Bash",
        "hooks": [
          {
            "type": "command",
            "command": "bash -c 'if echo \"$TOOL_INPUT\" | grep -qE \"(npm install|pnpm add|pnpm install|yarn add)\"; then pnpm licenses list --prod 2>/dev/null | grep -iE \"GPL|AGPL\" && echo \"Copyleft license detected\" || true; fi'"
          }
        ]
      }
    ]
  }
}
```

## Requirements

- `pnpm` (for `pnpm licenses list`)
- `jq`
- Standard POSIX tools (`find`, `grep`)

## License risk levels

| Level | Licenses | Action |
| ----- | -------- | ------ |
| Safe | MIT, ISC, BSD-2, BSD-3, Apache-2.0, 0BSD | Use freely |
| Review | LGPL-2.1, LGPL-3.0, MPL-2.0, CC-BY-4.0 | Check linking/distribution model |
| Blocked | GPL-2.0, GPL-3.0, AGPL-3.0, SSPL, UNLICENSED | Don't use in commercial/closed-source without legal review |

## Reference files

- **[License compatibility matrix](references/license-compatibility.md)** — compatibility between project and dependency licenses
- **[WASM audit guide](references/wasm-audit-guide.md)** — how to trace WASM binary source licenses

## Compatible with

- [Agent Skills spec](https://agentskills.io/specification) / [skills.sh](https://skills.sh)
- Claude Code, Cursor, and other agents supporting `SKILL.md`

## License

MIT
