#!/usr/bin/env bash
set -euo pipefail

image=${1:?Specify the locally built image}
container=$(docker run --platform linux/amd64 --detach --init --cap-drop ALL --security-opt no-new-privileges \
    --cpus 2 --memory 2g \
    --env ORCA_RELAY_SOCKET=/run/orca-relay/runtime.sock \
    "$image" serve --bind 127.0.0.1 --port 7768 --refuse-public --no-pairing)
trap 'docker rm -f "$container" >/dev/null' EXIT

docker exec "$container" orca-ide --version
docker exec "$container" codex --version
docker exec "$container" omp --version

for attempt in {1..45}; do
    if docker exec "$container" sh -c '
        direct=$(curl -sS --max-time 3 -o /dev/null -w "%{http_code}" http://127.0.0.1:7768/) &&
        relayed=$(curl -sS --max-time 3 -o /dev/null -w "%{http_code}" \
            --unix-socket /run/orca-relay/runtime.sock http://127.0.0.1:7768/) &&
        [ "$direct" = "404" ] && [ "$relayed" = "404" ] &&
        agent --version &&
        cursor-agent --version
    ' 2>/dev/null &&
        docker exec "$container" orca-ide status --json |
            jq -e '.ok and .result.runtime.reachable and (.result.runtime.state == "ready")' >/dev/null; then
        exit 0
    fi
    sleep 2
done

docker logs "$container"
exit 1
