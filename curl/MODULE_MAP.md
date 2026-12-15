# Module map

## Capabilities

Distribution `tigr_curl` exposes `import tigr_curl` (and `import curl`, from the release after v0.1.3). Release-verified target: windows-x64. See the [documentation](docs/README.md).

| Capability | Public API | Windows (WinHttp) | Linux (libcurl) |
| --- | --- | --- | --- |
| HTTP/HTTPS GET | `curl_get(url)` | yes | yes |
| HTTP/HTTPS POST | `curl_post(url, body)` | yes | yes |
| Arbitrary method | `curl_request(CurlRequest)` | yes | yes |
| Session / cookie jar | `curl_session()`, `CurlSession.get/post/request` | yes | yes |
| Custom headers | `CurlRequest.headers` | yes | yes |
| Timeout | `CurlRequest.timeout_ms` | per phase | whole transfer |
| Follow redirects | `CurlRequest.follow_redirects` | yes | yes |
| TLS verify disable | `CurlRequest.verify_tls = False` | yes | yes |
| HTTP proxy | `CurlRequest.proxy` | passed to WinHttp | passed to libcurl |
| HTTP/2 | `CurlRequest.http_version = "2"` | yes | yes |
| TLS min version | `CurlRequest.tls_min` | yes; no TLS 1.3 on Windows 10 | yes |
| Cipher list | `CurlRequest.ciphers` | ignored | yes |
| Browser impersonation | `CurlRequest.impersonate = "chrome"/"firefox"/"edge"` | TLS 1.2 minimum and HTTP/2 only | also cipher list; no browser fingerprint |
| Response headers | `CurlResponse.headers` | yes | yes |
| Response body bytes | `CurlResponse.body` | yes | yes |
| Encoding detection | `CurlResponse.encoding` | yes | yes |

## Source ownership

- `curl/__init__.tg`: main import, re-exports `tigr_curl`
- `tigr_curl/__init__.tg`: public re-exports
- `tigr_curl/curl_core.tg`: platform-neutral types, public API, redirects
- `tigr_curl/curl_cookies.tg`: URL handling and the scoped cookie jar
- `tigr_curl/curl_win.tg`: Windows / WinHttp backend (extern `winhttp.dll`)
- `tigr_curl/curl_linux.tg`: Linux / libcurl backend (extern `libcurl.so.4`)
- `tigr_curl_sys/__init__.tg`: platform backend selector (default: Windows)
- `tests/`: `run_tests.ps1`, `test_curl.tg`, `test_cookies.tg` and the loopback `test_server.ps1`

## Dependencies

- No install-time Tigr module dependencies.
- Windows runtime: `winhttp.dll`, `kernel32.dll` (system built-in).
- Linux runtime: `libcurl.so.4`, `libc.so.6` (standard distro packages).
