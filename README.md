# tigr-curl

HTTP/HTTPS client with TLS control and browser impersonation presets for Tigr.

- **Windows x64**: WinHttp API (kernel built-in, no extra DLLs)
- **Linux x64**: libcurl.so.4 (available on every mainstream distro)

Ported from [`curl_cffi`](https://github.com/lexiforest/curl_cffi) (Python, MIT) and
[`curl`](https://github.com/alexcrichton/curl-rust) (Rust, MIT/Apache-2.0).

## Install

```sh
daomai install tigr-curl
```

## Import

```python
import tigr_curl
```

## Quick start

```python
import tigr_curl

# Simple GET
resp = tigr_curl.curl_get("https://httpbin.org/get")
print(resp.status)        # 200
print(len(resp.body))     # bytes

# POST with body
body: list[u8] = [104, 105]
resp = tigr_curl.curl_post("https://httpbin.org/post", body)

# Full request object
req = tigr_curl.CurlRequest()
req.url = "https://httpbin.org/get"
req.method = "GET"
req.headers["Accept"] = "application/json"
req.timeout_ms = 10000
req.impersonate = "chrome"   # set TLS/HTTP fingerprint like Chrome 120
resp = tigr_curl.curl_request(req)

# Session with cookie jar
s = tigr_curl.curl_session()
r1 = s.get("https://httpbin.org/cookies/set?key=value")
r2 = s.get("https://httpbin.org/cookies")   # cookie sent automatically
```

## Linux backend selection

The module defaults to the Windows/WinHttp backend.
A Linux program selects libcurl by placing a one-line file `tigr_curl_sys.tg`
next to the program:

```python
# tigr_curl_sys.tg  (Linux)
from tigr_curl.curl_linux import *
```

## TLS impersonation

Set `req.impersonate` to `"chrome"`, `"firefox"`, or `"edge"` to configure the
cipher suite order, minimum TLS version, and ALPN protocols to match the
specified browser's TLS ClientHello.

**Windows / WinHttp**: Sets minimum TLS version and ALPN preference only.
Cipher suite order is controlled by the system's Schannel stack and cannot be
overridden at runtime. The JA3 fingerprint will differ from the real browser.

**Linux / libcurl + OpenSSL**: Sets cipher suites via `CURLOPT_SSL_CIPHER_LIST`
and `CURLOPT_TLS13_CIPHERS`, giving a much closer fingerprint to the real browser.

## Public API

```python
# Types
CurlRequest   # all request options; method="GET", timeout_ms=30000 by default
CurlResponse  # status, url, headers dict, body bytes, encoding str
CurlSession   # cookie jar shared between requests

# Shorthand functions
curl_get(url, timeout_ms=30000, verify_tls=True, proxy="", impersonate="") -> CurlResponse
curl_post(url, body, timeout_ms=30000, verify_tls=True, proxy="", impersonate="") -> CurlResponse
curl_request(req CurlRequest) -> CurlResponse

# Session
curl_session() -> CurlSession
CurlSession.get(url, timeout_ms=30000) -> CurlResponse
CurlSession.post(url, body, timeout_ms=30000) -> CurlResponse
CurlSession.request(req CurlRequest) -> CurlResponse

# Version
curl_version() -> str   # e.g. "tigr-curl/0.1.0 (windows)"
```

## CurlRequest fields

| Field | Type | Default | Description |
|---|---|---|---|
| `url` | str | `""` | Request URL |
| `method` | str | `"GET"` | HTTP method |
| `headers` | dict[str, str] | `{}` | Custom headers |
| `body` | list[u8] | `[]` | Request body bytes |
| `timeout_ms` | int | `30000` | Timeout in milliseconds |
| `follow_redirects` | bool | `True` | Follow HTTP redirects |
| `verify_tls` | bool | `True` | Verify TLS certificate |
| `proxy` | str | `""` | Proxy URL (e.g. `"http://proxy:8080"`) |
| `http_version` | str | `""` | `"1.1"`, `"2"`, or `""` (auto) |
| `tls_min` | str | `""` | Minimum TLS: `"1.2"`, `"1.3"`, or `""` |
| `ciphers` | str | `""` | OpenSSL cipher list string |
| `alpn` | list[str] | `[]` | ALPN protocols list |
| `cookies` | dict[str, str] | `{}` | Per-request cookies |
| `impersonate` | str | `""` | Browser preset: `"chrome"`, `"firefox"`, `"edge"` |

## Origin

Ported from:
- https://github.com/lexiforest/curl_cffi (MIT)
- https://github.com/alexcrichton/curl-rust (MIT/Apache-2.0)

The upstream license texts are in `LICENSE-UPSTREAM`.
Keep them and their copyright notices in every release.
