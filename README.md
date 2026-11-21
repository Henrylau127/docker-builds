# Docker builds

This repository builds NAS images from upstream releases. Add each new image under
`images/<name>/` with its own workflow under `.github/workflows/`.

## Orca

`ghcr.io/henrylau127/docker-builds/orca:latest` runs the headless Orca server on
Linux amd64 with Codex and Oh My Pi. The runtime downloads the selected Cursor
CLI release directly from Cursor and stores it in the persistent home volume.
Sign in to each provider inside the running container as `node`.

GitHub Actions resolves the stable upstream releases and checks the Node base
image digest every Saturday at 06:00 Hong Kong time. Changes to the Orca build
files also trigger a run. The workflow starts the image, checks all three CLI
versions and tests the server listener before pushing `latest` and a rollback
tag. Use **Orca Docker CI → Run workflow** to force a rebuild.

On initial publication, change the GHCR package visibility to public for
anonymous pulls. The NAS deploy consumes the published image and keeps
`/home/node` mounted across updates. The image starts with a loopback listener
and accepts a command override for the deployment's pairing address.

## n8n and Hindsight

| Image | Build context | Verification |
| --- | --- | --- |
| `ghcr.io/henrylau127/docker-builds/n8n-exif:latest` | `images/n8n-exif` | ExifTool, Chromium, and the two n8n Node.js timezone dependencies |
| `ghcr.io/henrylau127/docker-builds/hindsight-cursor:latest` | `images/hindsight-cursor` | Cursor CLI and the full Hindsight image's local embedding and reranker weights |

Both pipelines build for `linux/amd64` on changes and on Saturdays at 06:00
Hong Kong time. Use **n8n and Hindsight Docker CI → Run workflow** to rebuild.
The original sources are [n8n-exif at 9c7b148](https://github.com/Henrylau127/n8n-exif/tree/9c7b14806964816039f3f52803d14d40ca9333d8)
and [hindsight-cursor at a2c9bdb](https://github.com/Henrylau127/hindsight-cursor/tree/a2c9bdb259ee528ca725634058738104930db4ab).
Run `bash scripts/verify-local.sh` from either build context to test locally.
