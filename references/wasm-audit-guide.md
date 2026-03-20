# WASM Binary Audit Guide

## Why WASM Needs Special Attention

A `.wasm` binary in an npm package is compiled code. Its license is determined by the **source code** it was compiled from, not by the npm package's `package.json`.

Common pattern:
- npm package declares `"license": "MIT"` in `package.json`
- The JavaScript wrapper code is indeed MIT
- The `.wasm` binary was compiled from a Rust crate / C library with GPL or other license
- The GPL applies to the binary and anything that links against it

## Audit Steps

### 1. Find WASM binaries

```bash
find node_modules -name "*.wasm" 2>/dev/null
```

### 2. Identify the source package

For each `.wasm` file, find which npm package contains it:

```bash
# Example: node_modules/svg2pdf-wasm/svg2pdf_wasm_bg.wasm
# The package is svg2pdf-wasm
```

### 3. Check the npm package metadata

```bash
# Read the package.json
jq '{name, license, repository}' node_modules/<package>/package.json
```

### 4. Trace to the source repository

The `repository` field in `package.json` usually points to the source. Visit it and check:

- The LICENSE file at the repo root
- The license field in `Cargo.toml` (Rust) or `CMakeLists.txt` (C/C++)
- Any NOTICE or THIRD_PARTY files

### 5. Check for dual licensing

Some projects offer dual licenses (e.g., `MIT OR Apache-2.0`). The WASM binary may be available under the permissive option even if the default build is GPL.

Check the source repo for:
- `Cargo.toml` → `license = "MIT OR Apache-2.0"`
- Feature flags that change the license (common in ffmpeg, x264)

## Common WASM Packages and Their Source Licenses

These are examples — always verify current state in the source repo:

| npm package | Wrapper license | Source language | Source license | Notes |
| ----------- | --------------- | -------------- | -------------- | ----- |
| `svg2pdf-wasm` | Check repo | Rust | Check crate | Verify Cargo.toml |
| `pdfium-wasm` | Check repo | C++ (PDFium) | Apache-2.0 | Google's PDFium |
| `oniguruma` | MIT | C (Oniguruma) | BSD-2-Clause | Usually safe |
| `tree-sitter-*` | MIT | C/Rust | MIT | Usually safe |
| `shiki` (onig.wasm) | MIT | C | BSD-2-Clause | Uses Oniguruma |

## Decision Framework

```
Found .wasm file
  │
  ├─ Source license is permissive (MIT, BSD, Apache)?
  │   └─ Safe. No action needed.
  │
  ├─ Source license is LGPL?
  │   └─ WASM is statically linked by nature.
  │      LGPL dynamic linking exception does NOT apply.
  │      Treat as GPL for WASM binaries.
  │
  ├─ Source license is GPL/AGPL?
  │   └─ Blocked for commercial/closed-source.
  │      Options:
  │        1. Find alternative with permissive license
  │        2. Run GPL tool as subprocess (not WASM)
  │        3. Get commercial license from author
  │
  └─ Source license is unclear or missing?
      └─ Treat as UNLICENSED (all rights reserved).
         Do not ship until clarified.
```
