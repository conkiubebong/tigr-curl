# tigr_curl

HTTP/HTTPS client with TLS fingerprint control and browser impersonation presets for Tigr.
Uses WinHttp on Windows x64 and libcurl on Linux x64.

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
req.body = [u8(123), u8(125)]   # b"{}"
resp3: CurlResponse = curl_request(req)
```

## API

### `curl_get(url, timeout_ms, verify_tls, proxy, impersonate) -> CurlResponse`

Perform a GET request. All parameters after `url` are optional.

### `curl_post(url, body, timeout_ms, verify_tls, proxy, impersonate) -> CurlResponse`

Perform a POST request with the given body bytes.

### `curl_request(req: CurlRequest) -> CurlResponse`

Execute a fully configured `CurlRequest`.

### `curl_session() -> CurlSession`

Create a session that shares a cookie jar across requests.

### `curl_version() -> str`

Return the backend name and version string (e.g. `"WinHttp/10.0"`).

## TLS impersonation note

On Windows (WinHttp/Schannel), `impersonate` sets ALPN and TLS minimum version only;
cipher order is controlled at the system level and JA3 is not modified.
On Linux (libcurl/OpenSSL), `impersonate` also sets the cipher suite list for a
closer match to the target browser's TLS fingerprint.

## License

MIT or Apache-2.0.
