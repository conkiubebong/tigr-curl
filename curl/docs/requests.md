# Requests

Build a `CurlRequest`, set what you need and pass it to `curl_request`, or to [`CurlSession.request`](sessions.md).

```tigr
from tigr_curl import curl_request, CurlRequest, CurlResponse

def main() -> None:
    req: CurlRequest = CurlRequest()
    req.url = "https://httpbin.org/put"
    req.method = "PUT"
    req.headers["Content-Type"] = "application/json"
    req.cookies["theme"] = "dark"
    z: list[u8] = "{\"name\": \"tigr\"}".encode_utf8z()
    req.body = z[0:len(z) - 1]            # drop the NUL that encode_utf8z appends
    req.timeout_ms = 10000
    resp: CurlResponse = curl_request(req)
    print(str(resp.status))
    print(resp.body.decode_utf8())

main()
```

## Fields

| Field | Default | Meaning |
|---|---|---|
| `url: str` | `""` | full URL including `http://` or `https://` |
| `method: str` | `"GET"` | sent as given |
| `headers: dict[str, str]` | empty | extra request headers |
| `body: list[u8]` | empty | request body; empty means none |
| `cookies: dict[str, str]` | empty | sent to the host of `url`; see [Sessions](sessions.md#scookies) |
| `timeout_ms: int` | `30000` | see [Timeouts](#timeouts) |
| `follow_redirects: bool` | `True` | see [Redirects](#redirects) |
| `verify_tls: bool` | `True` | [certificate checks](tls-and-impersonation.md#certificate-checks) |
| `proxy: str` | `""` | proxy address, for example `http://127.0.0.1:8080` |
| `http_version: str` | `""` | `"2"` asks for HTTP/2; see [HTTP version](tls-and-impersonation.md#http-version) |
| `tls_min: str` | `""` | [minimum TLS version](tls-and-impersonation.md#minimum-tls-version) |
| `ciphers: str` | `""` | [cipher list](tls-and-impersonation.md#cipher-list), Linux only |
| `alpn: list[str]` | empty | stored, but neither backend uses it |
| `impersonate: str` | `""` | [browser preset](tls-and-impersonation.md#browser-presets) |

## Timeouts

- Windows: `timeout_ms` is applied separately to name resolution, connect, send and receive, so a whole request can take longer.
- Linux: `timeout_ms` limits the whole transfer, redirects included.

## Redirects

With `follow_redirects = True` redirects are followed and you receive the last response; `resp.url` is the URL reached. With `False` you receive the 3xx response itself.

Redirects behave as in `curl_cffi`:

| | |
|---|---|
| 301, 302 | a `POST` becomes `GET` without a body; `PUT` and `PATCH` keep their name but lose the body |
| 303 | the body is dropped and `POST` becomes `GET`; other methods keep their name |
| 307, 308 | method and body are repeated |
| another host, port or scheme | your `Authorization`, `Cookie` and `Host` headers are not sent; other headers are |
| limit | 30 redirects, then `status == -1` |

On Windows a redirect from `https` to `http` is refused (`status == -1`); on Linux it is followed. Only `http` and `https` targets are followed. Each hop is a new connection.

```tigr
from tigr_curl import curl_request, CurlRequest

def main() -> None:
    req: CurlRequest = CurlRequest()
    req.url = "https://httpbin.org/redirect/1"
    req.follow_redirects = False
    print(str(curl_request(req).status))  # 302

main()
```

## Proxy

`curl_get` and `curl_post` take `proxy` as an argument; `CurlRequest` has the field. When it is empty, Windows uses the WinHTTP default proxy setting of the system and libcurl applies its own defaults.

## Reusing a request object

When `impersonate` is set, sending the request writes the preset into the object (`tls_min`, `ciphers`, `alpn`, and `http_version` if it was empty). These values stay after you clear `impersonate`. Create a new `CurlRequest` for a different configuration.
