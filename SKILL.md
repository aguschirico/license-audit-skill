---
name: license-audit
description: >-
  Audit npm dependency licenses, WASM binaries, and postinstall scripts for compliance risks.
  Use when installing packages, adding dependencies, running pnpm add / npm install / yarn add,
  or when the user asks about license compliance, GPL contamination, copyleft risks,
  dependency auditing, or supply chain security. Also trigger after any AI agent installs
  packages automatically. Blocks GPL/AGPL/UNLICENSED in commercial projects.
license: MIT
compatibility: Requires pnpm (for `pnpm licenses list`), jq, and standard POSIX tools (find, grep).
metadata:
  author: aguschirico
  version: "1.0"
---

# License Audit

Audit production dependencies for license compliance, WASM binary provenance, and supply chain risks — using only native tools (pnpm, jq, find, grep). Zero external dependencies.

## Quick Start

Run the audit script from your project root:

```bash
bash path/to/license-audit/scripts/license-audit.sh
```

It checks four things:
1. **Copyleft licenses** (GPL, AGPL, SSPL) in production dependencies
2. **Missing licenses** (no `license` field or `UNLICENSED`)
3. **WASM binaries** that may have different licenses than their npm wrapper
4. **Postinstall scripts** that download external binaries

Exit code 1 if copyleft or missing licenses are found. Exit code 0 otherwise.

## License Policy

Default policy blocks these in commercial/closed-source projects:

| Status | Licenses | Action |
| ------ | -------- | ------ |
| Allowed | MIT, ISC, BSD-2-Clause, BSD-3-Clause, Apache-2.0, 0BSD, CC0-1.0, BlueOak-1.0.0 | Use freely |
| Review | LGPL-2.1, LGPL-3.0, MPL-2.0, CC-BY-4.0 | Check linking and distribution model |
| Blocked | GPL-2.0, GPL-3.0, AGPL-3.0, SSPL, UNLICENSED, no license | Do not use without legal review |

## When a Package Is Blocked

1. Identify the blocked package and its license
2. Check if it's a direct or transitive dependency (`pnpm why <package>`)
3. Search for an alternative with a permissive license
4. If no alternative exists, evaluate whether the dependency can be isolated (e.g., CLI tool invoked as subprocess instead of linked as library — this avoids GPL propagation in most cases)

## WASM Binary Auditing

When `.wasm` files are found, the npm package license is **not authoritative**. The binary inherits the license of the source code it was compiled from. To trace it:

1. Find the `.wasm` file: `find node_modules -name "*.wasm"`
2. Check the package's `package.json` for a `repository` field
3. Visit the source repo and check its LICENSE file
4. If the source is GPL but the npm wrapper says MIT, the GPL applies to the binary

For detailed guidance, see [references/wasm-audit-guide.md](references/wasm-audit-guide.md).

## Postinstall Script Risks

Packages with `postinstall` scripts can download arbitrary binaries at install time. The npm package may be MIT, but the downloaded binary could have any license — or none. Review what the script does before trusting the package.

## Claude Code Integration

### PostToolUse Hook (command-based)

Add to `.claude/settings.json` to auto-check after every package install:

```json
{
  "hooks": {
    "PostToolUse": [
      {
        "matcher": "Bash",
        "hooks": [
          {
            "type": "command",
            "command": "bash -c 'if echo \"$TOOL_INPUT\" | grep -qE \"(npm install|pnpm add|pnpm install|yarn add)\"; then pnpm licenses list --prod 2>/dev/null | grep -iE \"GPL|AGPL\" && echo \"⚠ Copyleft license detected\" || true; fi'"
          }
        ]
      }
    ]
  }
}
```

### PostToolUse Hook (prompt-based, recommended)

More contextual — the agent reasons about the problem and suggests alternatives:

```json
{
  "hooks": {
    "PostToolUse": [
      {
        "matcher": "Bash",
        "hooks": [
          {
            "type": "prompt",
            "prompt": "If the command just executed was a package install (npm install, pnpm add, yarn add), check for license issues: run `pnpm licenses list --prod 2>/dev/null | grep -iE 'GPL|AGPL'` and `find node_modules -name '*.wasm' 2>/dev/null`. If you find GPL/AGPL dependencies, identify them and suggest MIT/Apache-licensed alternatives. If you find WASM binaries, flag them and note that their license may differ from the npm package license."
          }
        ]
      }
    ]
  }
}
```

## Reference Files

- **[License compatibility matrix](references/license-compatibility.md)** — when to use for detailed compatibility questions between project license and dependency licenses
- **[WASM audit guide](references/wasm-audit-guide.md)** — when `.wasm` files are found and you need to trace the source license
