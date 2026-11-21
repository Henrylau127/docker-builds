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
