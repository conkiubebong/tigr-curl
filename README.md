# tigr-curl

HTTP/HTTPS client with TLS fingerprint control and browser impersonation presets for Tigr. Uses WinHttp on Windows x64 and libcurl on Linux x64. Useful when you need fine-grained control over cipher suites, ALPN, TLS minimum version, or need to match a browser's TLS/JA3 fingerprint.

## Install

```
daomai install tigr-curl
```

## Quick start

```tigr
from tigr_curl import curl_get, curl_post, curl_request, curl_session
from tigr_curl import CurlRequest, CurlResponse

# Simple GET
resp: CurlResponse = curl_get("https://example.com/")
print(str(resp.status))   # 200

# GET with browser impersonation
resp2: CurlResponse = curl_get("https://example.com/", 30000, True, "", "chrome")

# Custom request
req: CurlRequest = CurlRequest()
req.url = "https://example.com/api"
req.method = "POST"
req.headers["Content-Type"] = "application/json"
req.body = [123, 125]   # b"{}"
resp3: CurlResponse = curl_request(req)
```

## API

### `curl_get(url: str, timeout_ms: int, verify_tls: bool, proxy: str, impersonate: str) -> CurlResponse`
Perform a GET request. All parameters after `url` are optional and have sensible defaults (30 s timeout, TLS verification on, no proxy, no impersonation).

### `curl_post(url: str, body: list[u8], timeout_ms: int, verify_tls: bool, proxy: str, impersonate: str) -> CurlResponse`
Perform a POST request with the given body bytes.

### `curl_request(req: CurlRequest) -> CurlResponse`
Execute a fully configured `CurlRequest`.

### `curl_session() -> CurlSession`
Create a session that shares a cookie jar across requests.

### `curl_version() -> str`
Return the backend name and version string (e.g. `"WinHttp/10.0"`).

### `CurlRequest`
Request configuration. Key fields: `url: str`, `method: str`, `headers: dict[str, str]`, `body: list[u8]`, `timeout_ms: int`, `follow_redirects: bool`, `verify_tls: bool`, `proxy: str`, `http_version: str`, `tls_min: str`, `ciphers: str`, `alpn: list[str]`, `cookies: dict[str, str]`, `impersonate: str` (`"chrome"`, `"firefox"`, `"edge"` or `""`).

### `CurlResponse`
Response data. Fields: `status: int`, `url: str`, `headers: dict[str, str]`, `body: list[u8]`, `encoding: str`.

### `CurlSession`
Cookie-sharing session. Methods: `get(url, timeout_ms) -> CurlResponse`, `post(url, body, timeout_ms) -> CurlResponse`, `request(req) -> CurlResponse`.

## Platform support

| Platform | Status |
|----------|--------|
| Windows x64 | ✅ |
| Linux x64 | ✅ |
| Android ARM64 | ❌ |

## License
MIT or Apache-2.0 — see LICENSE files.
