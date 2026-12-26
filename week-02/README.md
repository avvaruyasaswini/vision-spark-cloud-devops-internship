# Week 02: Git workflow and local reverse proxy

A small library site served by Python behind a dedicated loopback-only Nginx proxy.
Tested with Git 2.43.0, Python 3.12.3, curl 8.5.0 and Nginx 1.24.0 on Ubuntu.

```text
Client -> Nginx :8082 -> Python :8001 -> HTML pages
          +-> /health (served by Nginx)
```

## Run and test

From the `week-02` directory:

```bash
mkdir -p run
nginx -p "$PWD/" -c nginx.conf -t
python3 -m http.server 8001 --bind 127.0.0.1 --directory site
# In a second terminal, also in week-02:
nginx -p "$PWD/" -c nginx.conf
curl -i http://127.0.0.1:8082/
curl -i http://127.0.0.1:8082/health
tail -n 10 run/error.log
nginx -p "$PWD/" -c nginx.conf -s quit
# Stop Python with Ctrl+C in the first terminal.
```

## Actual results

Configuration test: `syntax is ok` and `test is successful`.
Requests below use `curl -i` on 127.0.0.1.

| Request | Expected | Actual | Observation |
|---|---|---|---|
| :8001/ | 200 | 200 | Direct home page |
| :8082/ | 200 | 200 | Proxied home page |
| :8082/notice.html | 200 | 200 | Notice through proxy |
| :8082/missing.html | 404 | 404 | Missing file |
| :8082/health | 200 | 200 | `Proxy healthy` |
| :8001/notice.html | 200 | 200 | Direct notice |
| :8001/missing.html | 404 | 404 | Direct missing file |
| :8001/ (Python stopped) | Connection failure | curl 7 | Refused |
| :8082/ (Python stopped) | 502 | 502 | Bad Gateway |
| :8082/health (Python stopped) | 200 | 200 | Nginx still healthy |
| :8082/ (Python restarted) | 200 | 200 | Home restored |

Error-log excerpt after stopping Python:
> connect() failed (111: Connection refused) while connecting to upstream
> upstream: "http://127.0.0.1:8001/"

## Git branch and rollback

`feature/library-notice` was merged into main with `--no-ff` (2822f16).
Commit 21593bf temporarily changed the heading to `Incorrect Library Notice`.
`git revert --no-edit HEAD` created 051dee5 and restored `Library Notice`.
The proxied notice returned the restored heading without an Nginx reload.
Outputs and Git graph are in `evidence/`.

## Limitations

Local HTTP only, bound to loopback; this is a lab, not a production deployment.
Python's HTTP server is for testing. `/health` checks Nginx, not the backend.

## Failure and recovery procedure

Stop only Python with Ctrl+C, then request :8001/, :8082/ and :8082/health.
Check `run/error.log`, restart Python with the command above, and request :8082/ again.


## Local bare Git remote

A temporary bare repository was initialized with `git init --bare`. The `main` branch was pushed to it and cloned back without changing the GitHub remote. The clone's latest three commits matched the source. See `evidence/local-remote.txt`.

## Localhost lookup

`getent hosts localhost` returned `::1 localhost` in this environment. `::1` is the IPv6 loopback address and refers to the local machine. See `evidence/localhost.txt`.

## Forwarded headers and TLS

- Browser to Nginx: HTTP on `127.0.0.1:8082`.
- Nginx to Python: HTTP on `127.0.0.1:8001`, with `Host` and `X-Real-IP` headers set.
- With HTTPS/TLS, the browser-to-proxy connection would be encrypted. The proxy-to-backend connection could still use HTTP or separately configured HTTPS. This lab does not implement TLS.
