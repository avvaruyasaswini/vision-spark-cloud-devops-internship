# Containerized Library Notice Board

## Overview

A two-page static Library Notice Board containerized using Docker and Docker Compose. The application uses an Nginx reverse proxy and a Python HTTP server running in separate containers.

## Architecture

```mermaid
flowchart TD
    A[Browser] -->|127.0.0.1:8080| B[Nginx Reverse Proxy]
    B -->|web:8000| C[Python Web Container]
    C --> D[index.html]
    C --> E[notice.html]

    subgraph Docker Network
        B
        C
    end
```

- The proxy publishes port `8080` on the host loopback interface.
- Nginx listens on container port `80`.
- The backend listens on container port `8000`.
- Both services communicate through the internal `board` network.
- The backend has no published host port.
- Nginx configuration is mounted read-only.

## Technology Stack

- Docker Engine
- Docker Compose
- Python 3.12 slim
- Python `http.server`
- Nginx Alpine
- HTML

## Project Structure

```text
week-03/
├── Dockerfile
├── compose.yaml
├── .dockerignore
├── README.md
├── html/
│   ├── index.html
│   └── notice.html
├── nginx/
│   └── default.conf
├── evidence/
├── guided/
└── walkthrough/
```

## Setup and Execution

Prerequisites:
- Docker Engine
- Docker Compose
- A free host port 8080
- curl

From the `week-03` directory:

```bash
docker compose -p w03notice config

docker compose -p w03notice up -d --build

docker compose -p w03notice ps
```

Open or test the application:

```bash
curl -i http://127.0.0.1:8080/
curl -i http://127.0.0.1:8080/notice.html
```

Both endpoints should return HTTP 200.

## Implementation Details

### Backend

The backend image uses `python:3.12-slim`.

- Copies only the HTML directory into `/app`.
- Creates a dedicated application user with UID 10001.
- Runs the Python HTTP server as the non-root user.
- Listens on port 8000.

### Reverse Proxy

Nginx forwards incoming requests to the backend using the Compose service name `web:8000`.

The configuration uses Docker DNS resolution to handle backend service address changes.

### Health Check

The backend health check requests `/notice.html` locally. Compose uses `service_healthy` so the proxy waits for the backend to become healthy before starting.

### Security

- Backend runs as a non-root user.
- All Linux capabilities are dropped from the backend.
- Backend has no host-published port.
- Proxy is bound to `127.0.0.1:8080`.
- Nginx configuration is mounted read-only.
- The Docker build context is restricted using `.dockerignore`.

## Verification and Test Results

| Test | Observed result |
|---|---|
| Compose configuration validation | Passed |
| Home page request | HTTP 200 |
| Notice page request | HTTP 200 |
| Backend health check | Healthy |
| Backend runtime user | UID 10001 |
| Linux capability restriction | All capabilities dropped |
| Backend host port | Not published |
| Proxy host port | 127.0.0.1:8080 |
| Backend stopped | HTTP 502 through proxy |
| Backend restarted | Healthy |
| Requests after recovery | HTTP 200 |

### Image Rebuild Test

The notice content was changed and the backend image rebuilt.

| Stage | Image ID |
|---|---|
| Before rebuild | `7d9342f6a6d132aea4ce7f4094bdf78fcabdb30ad823e665a8051d8f8d32e4c2` |
| After rebuild | `f849d9a245fa6e8e153c70bed0f77125756e2c1d8e613debe57927190684070b` |

The rebuilt backend container was recreated and served the updated notice.

### Failure and Recovery Test

When the backend was stopped, Nginx remained running but returned HTTP 502 because the upstream service was unavailable.

After restarting the backend and waiting for its health check to pass, both pages returned HTTP 200 again.

### Named Volume Test

A separate guided exercise demonstrated Docker volume persistence.

- Data stored in a named volume remained available after its writer container was removed.
- Data stored only in the original container's writable layer was absent from the replacement container.

See `evidence/ex6.log` and `evidence/guided.md`.

## Guided Exercises

The guided exercises cover:

1. Containers versus virtual machines.
2. Images, layers and registries.
3. Dockerfiles and build context.
4. Container lifecycle.
5. Ports and networks.
6. Named volumes.
7. Docker Compose.
8. Environment variables.
9. Logs, health checks and resource limits.
10. Security and release hygiene.

Results and observations are documented in `evidence/guided.md` and the corresponding exercise logs.

## Image Versions and Environment

- Backend base image: `python:3.12-slim`
- Recorded Python base image digest: `sha256:df5f432ededef71dda688441d1e57f631b2427541ac6cce5cf65da41745d3f76`
- Proxy image: `nginx:alpine`
- Backend application image: `vs-notice-web:lab`

The Python and Nginx tags are mutable tags rather than permanently pinned versions. The image IDs and build evidence above document the tested backend builds.

The recorded test environment used Docker Engine 29.10.2 and Docker Compose v5.8.1.

## Limitations

- Python's built-in HTTP server is suitable for this demonstration, not production deployment.
- The application serves static HTML only.
- The proxy uses HTTP rather than HTTPS.
- Image tags are not digest-pinned.
- The application does not require persistent storage for its static page content.

## Cleanup

From the `week-03` directory:

```bash
docker compose -p w03notice down
```

Remove only specifically identified lab-created test volumes when they are no longer needed. Do not remove unrelated Docker volumes.

## Evidence

Screenshots and logs demonstrating the build, deployment, image rebuild, health checks, failure recovery, named-volume persistence and security review are available in the `evidence/` directory.
