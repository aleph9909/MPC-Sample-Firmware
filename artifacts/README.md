# Complete original source snapshot

The worker's original 17,909,328-byte `melodee-smart-warp-v0.1-source.tar.gz` was split into two binary parts because the upload transport cannot send its base64 representation in one request. No recompression or content change was made.

From the repo root, run:
```bash
bash scripts/reconstruct-archive.sh /absolute/path/to/melodee-smart-warp-v0.1-source.tar.gz
```

Original SHA-256:
`daccfb49c8e654d39b40f806f58d23c5f65e2c9a875d9876cc31c7e25f51ed4a`.

The script verifies the parts against SHA256SUMS and the assembled archive against the original digest. The snapshot includes pinned submodule contents and licenses but no Git metadata. Use scripts/prepare-source.sh for actual development and packaging. Preserve upstream attribution and licensing; keep private.
