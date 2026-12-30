# Containerized library notice board

A fictional two-page site for the Week 03 Docker lab.
Status: built and verified locally; see the evidence below.

## Architecture
Browser -> 127.0.0.1:8080 -> Nginx proxy :80 -> web :8000
The proxy and web share the internal board network. Only the proxy is
published to loopback. The web image serves html/ as UID 10001.
The health check requests /notice.html locally. Nginx uses Docker DNS
to re-resolve the web service. Its configuration is mounted read-only.
Python http.server is for this local demonstration, not production.

## Run and inspect
From this directory, verify a local Docker context before running:

    docker context show
    docker compose -p w03notice config
    docker compose -p w03notice up -d --build
    docker compose -p w03notice ps
    curl -i http://127.0.0.1:8080/
    curl -i http://127.0.0.1:8080/notice.html

## Cleanup

    docker compose -p w03notice down

Remove only lab-created test volumes by their exact names.

## Sheet 3 supplied walkthrough

The unchanged Campus example is in `walkthrough/`, separate from the Library project. With project `vs-week03`, the web service became healthy, the proxy published `127.0.0.1:8080`, the Campus page returned HTTP 200, and `id` reported UID/GID 65534. See `evidence/walkthrough-up.log` and `evidence/walkthrough-test.log`.

The walkthrough containers and network were removed after testing; the Library proxy was restarted and both Library pages returned HTTP 200.


## Verification and observations
The proxy also joins a separate edge network so Docker Desktop can publish its loopback port; web remains only on the internal board network and drops all capabilities. The web healthcheck fetches /notice.html.

With project w03notice, the web became healthy and only the proxy published 127.0.0.1:8080. Both / and /notice.html returned HTTP 200. The web ran as UID 10001. See evidence/notice-ready.log, evidence/notice-recovery.log and evidence/notice-status.png.

The fictional Saturday hours changed from 9-5 to 10-4. Rebuilding the web image changed its ID; the update was served with HTTP 200. See evidence/notice-image-before.log, notice-image-after.log, notice-rebuild.log and notice-after.log.

Stopping web left the proxy up but produced HTTP 502; proxy logs showed a web DNS timeout. Web exited 137, not a clean graceful stop. After starting it again, both pages returned HTTP 200 at the same address. See evidence/notice-failure.log and notice-recovery.log.

In the separate guided volume exercise, a new container read volume-kept after the writer was removed, while the writer's writable-layer file was absent. The test volume was removed afterwards. See evidence/ex6.log and evidence/guided.md. The notice site does not use a volume for page content.

The build succeeded with a useradd warning that UID 10001 exceeds SYS_UID_MAX. Browser screenshot: evidence/notice-browser.png.

## Prerequisites and images
A running local Docker Engine with Compose, curl, and a free loopback port 8080 are required. Run the commands above from week-03. The lab used Docker Engine 29.10.2 and Compose v5.8.1 on Docker Desktop 4.103.0.

The backend is built from python:3.12-slim as vs-notice-web:lab; the proxy uses nginx:alpine. These tags are mutable, not digest-pinned. The recorded backend IDs start 7d9342f6 before and f849d9a2 after rebuilding; full IDs are in the image logs.
