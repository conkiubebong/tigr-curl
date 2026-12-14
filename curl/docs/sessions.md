# Sessions and cookies

A `CurlSession` keeps a cookie jar (`cookies: dict[str, str]`) across requests. Create one with `curl_session()`.

```tigr
from tigr_curl import curl_session, CurlSession, CurlRequest, CurlResponse

def main() -> None:
    s: CurlSession = curl_session()
    first: CurlResponse = s.get("https://httpbin.org/response-headers?Set-Cookie=user%3Dalice")
    print(str(first.status) + ", cookies in jar: " + str(len(s.cookies)))
    second: CurlResponse = s.get("https://httpbin.org/cookies")
    print(second.body.decode_utf8())
    body: list[u8] = [104, 105]           # "hi"
    third: CurlResponse = s.post("https://httpbin.org/post", body)
    print(str(third.status))
    req: CurlRequest = CurlRequest()
    req.url = "https://httpbin.org/headers"
    req.headers["X-Trace"] = "1"
    print(str(s.request(req).status))

main()
```

| Method | Use |
|---|---|
| `get(url, timeout_ms=30000)` | GET |
| `post(url, body, timeout_ms=30000)` | POST |
| `request(req)` | a full [`CurlRequest`](requests.md), needed for headers, proxy or TLS settings |

A session shares only the cookie jar. Each request opens its own connection.

## Limits of the cookie jar

The jar stores `name=value` pairs and nothing else.

- **No domain, path, `Secure` or expiry handling.** Every cookie in the jar is sent with every request of the session, to any host. Use one session per site, and do not send a session that holds credentials to another host.
- **Cookies set by a redirect response are not stored.** Only the headers of the final response are read. A login that answers with 302 and `Set-Cookie` leaves the jar empty. Set `follow_redirects = False` and follow the `Location` header yourself.
- A cookie given in `req.cookies` is added after the jar's cookies; a name present in both is sent twice.

```tigr
from tigr_curl import curl_session, CurlSession, CurlRequest, CurlResponse

def main() -> None:
    s: CurlSession = curl_session()
    req: CurlRequest = CurlRequest()
    req.url = "https://httpbin.org/cookies/set?foo=bar"
    req.follow_redirects = False
    resp: CurlResponse = s.request(req)
    print(str(resp.status) + " " + s.cookies["foo"])   # 302 bar

main()
```

You can also fill or clear `s.cookies` directly.
