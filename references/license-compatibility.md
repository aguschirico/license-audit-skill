# License Compatibility Matrix

## Project License → Dependency License Compatibility

This matrix shows whether a dependency license is compatible with your project's license. "Compatible" means you can legally distribute your project with that dependency.

### If your project is MIT

| Dependency license | Compatible? | Notes |
| ------------------ | ----------- | ----- |
| MIT | Yes | No restrictions |
| ISC | Yes | Equivalent to MIT |
| BSD-2-Clause | Yes | No restrictions |
| BSD-3-Clause | Yes | Must retain attribution |
| Apache-2.0 | Yes | Must retain NOTICE file if present |
| 0BSD | Yes | No restrictions at all |
| CC0-1.0 | Yes | Public domain dedication |
| BlueOak-1.0.0 | Yes | Permissive, modern language |
| LGPL-2.1 | Depends | OK if dynamically linked (npm default). Static linking triggers copyleft |
| LGPL-3.0 | Depends | Same as LGPL-2.1 |
| MPL-2.0 | Depends | OK if you don't modify the MPL-licensed files. Modified files must stay MPL |
| CC-BY-4.0 | Depends | OK for content/docs. Unusual for code — review terms |
| GPL-2.0 | No | Requires your entire project to be GPL-2.0 |
| GPL-3.0 | No | Requires your entire project to be GPL-3.0 |
| AGPL-3.0 | No | GPL + network use trigger. Any SaaS use requires source disclosure |
| SSPL | No | Stronger than AGPL. Service providers must open-source entire stack |
| UNLICENSED | No | All rights reserved by default. No permission granted |
| No license field | No | Same as UNLICENSED — copyright applies automatically |

### If your project is Apache-2.0

Same as MIT above, with one addition:
- Apache-2.0 includes a patent grant. GPL-2.0 is incompatible because it doesn't allow additional restrictions (the patent clause counts as one). GPL-3.0 resolved this — Apache-2.0 + GPL-3.0 dependencies are technically compatible, but your project becomes GPL-3.0.

### If your project is proprietary/commercial

Same restrictions as MIT. Additionally:
- You cannot distribute GPL/AGPL source or binaries as part of your product
- LGPL is OK only if the LGPL component is dynamically linked and replaceable by the end user
- Some licenses (BSD-4-Clause, Commons Clause) have additional commercial restrictions — review individually

## Copyleft Propagation

Copyleft "infects" through **linking**, not through mere proximity in `node_modules`:

- **npm packages are typically linked** — `require()` or `import` creates a derivative work
- **CLI tools invoked as subprocesses** do NOT propagate copyleft (separate process = separate work)
- **WASM binaries** are compiled code — they propagate the license of their source

### The subprocess workaround

If you need GPL functionality, invoke it as a CLI tool instead of importing it as a library. This creates process isolation which avoids copyleft propagation. This is how many commercial products use `ffmpeg` (GPL) — they run the binary as a separate process instead of linking against `libavcodec`.

## SPDX License Identifiers

The `license` field in `package.json` uses SPDX identifiers. Common variants to watch for:

| SPDX ID | What it means |
| ------- | ------------- |
| `GPL-2.0-only` | Exactly GPL 2.0, no later versions |
| `GPL-2.0-or-later` | GPL 2.0 or any later version |
| `GPL-3.0-only` | Exactly GPL 3.0 |
| `GPL-3.0-or-later` | GPL 3.0 or any later version |
| `AGPL-3.0-only` | AGPL 3.0 only |
| `AGPL-3.0-or-later` | AGPL 3.0 or later |
| `UNLICENSED` | Not licensed for use (npm convention) |
| `SEE LICENSE IN <file>` | Custom license, must read the file |

When `license` is an SPDX expression like `(MIT OR Apache-2.0)`, the user can choose either license. When it's `(MIT AND GPL-3.0)`, both apply simultaneously.
