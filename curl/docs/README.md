# tigr-curl documentation

| Page | Read it for |
|---|---|
| [Getting started](getting-started.md) | install, first GET and POST, imports |
| [Requests](requests.md) | `CurlRequest` fields, headers, timeouts, redirects, proxy |
| [Responses and errors](responses-and-errors.md) | `CurlResponse`, status `-1`, headers, encoding |
| [Sessions and cookies](sessions.md) | `CurlSession` and what its cookie jar does not do |
| [TLS and impersonation](tls-and-impersonation.md) | certificate checks, TLS version, HTTP/2, browser presets |
| [Platforms](platforms.md) | Windows and Linux backends, selecting the Linux one |
| [Troubleshooting](troubleshooting.md) | common failures |
| [Architecture](architecture.md) | source files, backend interface, tests |

The behaviour described here was checked on Windows 10 x64 (build 19045) and on Debian x86-64 under WSL 2 with libcurl 8.14.1 and OpenSSL. Other versions of either system may differ, in particular for TLS and HTTP/2.
