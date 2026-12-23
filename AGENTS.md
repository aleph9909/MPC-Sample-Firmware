# Instructions for VRTRX and implementation workers

Start with README.md and VRTRX_NEXT.md. The primary build input is patches/melodee-smart-warp-v0.1.patch, NOT archive/starter/. Read upstream AGENTS.md after reconstructing the clone and follow the applicable submodule policies.

- Scope is non-destructive sample timing / Smart Warp only; don't add FX, per-step sequencing, a different DSP, triplets, new project formats or modify the separate live Looper without a new user request.
- Preserve Melodee by Kerem Kiliç (Ellic Studio) attribution and notices. No stock firmware modification, injection, extraction or flashing.
- Keep core/base/SDK revisions pinned; do not change them casually. Never allocate, lock or do file I/O in render(). Prefer existing command, history, serialization and DSP paths.
- Work in a new isolated clone/branch; do not force-push, rewrite main, delete existing files or push to upstream. Add evidence, fixes and the final package to this private repository only, with clear provenance.
- Never commit or print signing keys/tokens, device dumps, unrelated projects or private samples. Use a dedicated private test signing key and matching public key, not the upstream production key. No public releases.
- Do not use paid infrastructure, grant new privileges, change host security policy, or install on hardware without user authorization. Report any blocker precisely with commands and error output (redact secrets).
- Report host, ARM64 and physical tests distinctly. A build is not proof of device validation; do not mark unchecked hardware items as passed.
