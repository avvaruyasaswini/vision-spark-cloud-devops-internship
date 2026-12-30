# Guided practice: expected behavior
These predictions precede the actual observations below; logs are in this folder.

## 1. Containers and virtual machines
A VM has a guest kernel and filesystem; isolation is via a hypervisor.
Its binaries are installed in the guest. A container gets binaries and
filesystem layers from an image and shares the host Linux kernel.
Namespaces isolate processes; cgroups limit resources. When PID 1 exits,
the container stops and no longer appears in docker ps.

## 2. Images, layers and registries
Expected: two containers from one image have distinct container IDs but share
an image ID. Removing stopped containers does not remove their image.

## 3. Dockerfile and context
Expected: changing copied HTML invalidates that COPY layer. Earlier unchanged
layers can be cached; cache alone does not prove a stale page is served.

## 4. Lifecycle
Expected: a one-shot command exits and appears in ps -a with its exit code.
A web server stays running until stopped; graceful stop ends its main process.

## 5. Ports and networks
Expected: the second bind to host 8080 fails. Host 8081 can map to its port 80;
each container has its own network namespace and can listen on port 80.

## 6. Volumes
Expected: named-volume data survives removal of its container; data only in
the removed container's writable layer does not. Remove only the test volume.

## 7. Compose
Expected: proxy serves web through the same host address. Stopping web causes
a proxy error; restarting it should restore HTTP after name resolution.

## 8. Environment
Expected: different non-sensitive values produce different output from the same
image without rebuilding. An absent variable uses the program's default or fails.

## 9. Logs, health and limits
Expected: a running proxy can return an HTTP error while its backend is down.
A useful health check requests a local endpoint; logs should identify upstream
failures. A clearer message could include a timestamp and backend name.

## 10. Security and release hygiene
Proposed: run the web server as non-root and restrict copied files to the HTML
directory. This reduces privileges and image contents but requires readable
files and an unprivileged port. Review mounts, ports and secrets; see results below.

# Guided practice: actual observations
1. WSL and Alpine reported the same 5.15.167.4-microsoft-standard-WSL2 kernel. The one-shot PID 1 exited 0 and appeared in ps -a but not ps. The VM comparison above is conceptual, not an additional VM test. See ex1.log.
2. Two named containers used the same Alpine image ID; a marker in one was absent in the other. Both exited 0 and were removed. See ex2.log.
3. Changing index.html from Version one to Version two gave distinct v1/v2 image IDs and contents. The base was cached; COPY reran. See ex3 logs.
4. The one-shot container exited 0; nginx remained running until stopped, with exit 0. Both test containers were removed. See ex4.log.
5. A second loopback bind to 8080 failed as allocated. Port 8081 worked: 8080 returned Version one and 8081 Version two. See ex5.log.
6. A fresh reader retained volume-kept after the writer was removed; layer-only was absent. The test volume was then removed. See ex6.log.
7. Internal-only proxy initially had no host binding. Adding an edge network yielded HTTP 200 at 127.0.0.1:8080. Stopping web left proxy up and produced 502 with a DNS timeout. After restart, an immediate 502 became 200 on retry. See ex7 logs.
8. The same Alpine image printed theme=blue, theme=green and theme=default with two non-sensitive environment values and no value. See ex8.log.
9. A missing-path probe returned 404: nginx stayed running but was unhealthy, while index.html returned 200. A corrected index probe was healthy. Logs identify the missing file. See ex9-bad.log and ex9-good.log.
10. Review found appuser UID 10001, only HTML in /app, no backend host port, and a loopback proxy with read-only config. No secrets were intentionally included.
   Dropping all Linux capabilities left the web process healthy with CapEff zero and HTTP 200. Tradeoff: applications needing capabilities may fail. See ex10-review.log and ex10-harden-test.log.

