# tigr_curl

HTTP/HTTPS client for Tigr with a cookie-sharing session and TLS settings. It uses WinHttp on Windows x64 and libcurl on Linux x64. Some TLS settings work on one backend only, and the browser presets do not reproduce a browser fingerprint; check [TLS and impersonation](curl/docs/tls-and-impersonation.md) before relying on them.

## Install

```
daomai install tigr_curl
```

Linux programs also need a one-line backend file next to their source; see [Platforms](curl/docs/platforms.md).

## Quick start

```tigr
from tigr_curl import curl_get, CurlResponse

def main() -> None:
    resp: CurlResponse = curl_get("https://example.com/")
    print(str(resp.status))               # 200, or -1 if the request failed
    if resp.status == 200:
        print(resp.body.decode_utf8())

main()
```

## Imports

| Import | Gives | Page |
|---|---|---|
| `tigr_curl` | requests, responses, sessions | [Getting started](curl/docs/getting-started.md), [Requests](curl/docs/requests.md), [Sessions](curl/docs/sessions.md) |
| `curl` | the same API under the main name (not in v0.1.3; comes with the next release) | [Getting started](curl/docs/getting-started.md) |
| `tigr_curl_sys` | the backend selector, replaced by a local file on Linux | [Platforms](curl/docs/platforms.md) |

Full index: [curl/docs/README.md](curl/docs/README.md). Licence: MIT or Apache-2.0 ([LICENSE-MIT](curl/LICENSE-MIT), [LICENSE-APACHE](curl/LICENSE-APACHE)); upstream notices in [LICENSE-UPSTREAM](curl/LICENSE-UPSTREAM).
