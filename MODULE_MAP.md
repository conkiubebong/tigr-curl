# Module map

## Capabilities

Distribution `tigr-curl` exposes `import tigr_curl`.

| Capability | Public API | Verified targets |
| --- | --- | --- |
| HTTP/HTTPS GET | `curl_get(url)` | windows-x64, linux-x64 |
| HTTP/HTTPS POST | `curl_post(url, body)` | windows-x64, linux-x64 |
| Arbitrary method | `curl_request(CurlRequest)` | windows-x64, linux-x64 |
| Session / cookie jar | `curl_session()`, `CurlSession.get/post/request` | windows-x64, linux-x64 |
| Custom headers | `CurlRequest.headers` | windows-x64, linux-x64 |
| Timeout | `CurlRequest.timeout_ms` | windows-x64, linux-x64 |
| Follow redirects | `CurlRequest.follow_redirects` | windows-x64, linux-x64 |
| TLS verify disable | `CurlRequest.verify_tls = False` | windows-x64, linux-x64 |
| HTTP proxy | `CurlRequest.proxy` | windows-x64, linux-x64 |
| HTTP/2 | `CurlRequest.http_version = "2"` | windows-x64 (Win10+), linux-x64 |
| TLS min version | `CurlRequest.tls_min` | windows-x64, linux-x64 |
| Cipher list | `CurlRequest.ciphers` | linux-x64 (best-effort on windows) |
| Browser impersonation | `CurlRequest.impersonate = "chrome"/"firefox"/"edge"` | linux-x64 (partial on windows) |
| Response headers | `CurlResponse.headers` | windows-x64, linux-x64 |
| Response body bytes | `CurlResponse.body` | windows-x64, linux-x64 |
| Encoding detection | `CurlResponse.encoding` | windows-x64, linux-x64 |

## Source ownership

- `tigr_curl/curl_core.tg` — platform-neutral types and public API
- `tigr_curl/curl_win.tg` — Windows / WinHttp backend (extern winhttp.dll)
- `tigr_curl/curl_linux.tg` — Linux / libcurl backend (extern libcurl.so.4)
- `tigr_curl_sys.tg` — platform backend selector (default: Windows)

## Dependencies

- No install-time Tigr module dependencies.
- Windows runtime: `winhttp.dll`, `kernel32.dll` (system built-in).
- Linux runtime: `libcurl.so.4`, `libc.so.6` (standard distro packages).
