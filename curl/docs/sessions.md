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

## Which cookies are sent

The rules are those of `curl_cffi`, which leaves them to libcurl's cookie engine. Both backends behave the same.

A cookie set by a server is kept with its scope:

- **Host.** Without a `Domain` attribute it goes back to that host only. With `Domain` it also goes to subdomains. A `Domain` that does not cover the host that sent it, or that has a single label, rejects the cookie.
- **Path.** `Path`, or the directory of the request path when there is none.
- **Secure.** Sent over `https` only, and for `localhost`, `127.0.0.1` and `::1` without a proxy, as libcurl does. A plain connection to another host cannot set or replace a `Secure` cookie. The `__Secure-` and `__Host-` name prefixes are enforced.
- **Expiry.** `Max-Age` and `Expires` are honoured; an expired cookie leaves the jar.

A URL whose host cannot be read unambiguously (`user@host`, `%` escapes, non-ASCII names) gets and stores no server cookies.

## `s.cookies`

`s.cookies` is a `name -> value` view. When two hosts set the same name, both cookies are kept and each goes to its own host; the dictionary shows the one set last. `del s.cookies[name]` or `s.cookies.clear()` removes every cookie of that name.

A value you assign yourself has no domain. It goes to the host of **each URL you request**, whatever that host is, but not along a redirect to another host. A server's cookie of the same name takes its place on that server's host. Use a separate session for a host that must not receive it.

`req.cookies` works the same way for one request: it replaces a jar cookie of the same name and is not stored.

## Redirects

Cookies set by a redirect response are stored, and every hop gets the cookies that match its own URL.

```tigr
from tigr_curl import curl_session, CurlSession, CurlRequest, CurlResponse

def main() -> None:
    s: CurlSession = curl_session()
    req: CurlRequest = CurlRequest()
    req.url = "https://httpbin.org/cookies/set?foo=bar"
    resp: CurlResponse = s.request(req)                 # follows the 302
    print(str(resp.status) + " " + s.cookies["foo"])    # 200 bar

main()
```

## Differences from curl_cffi

- `cookies` is a plain dictionary, not a `Cookies` object: there is no way to give a cookie a domain or path, or to read the scope of one.
- There is no public suffix list, so a server on `a.co.uk` can set a cookie for all of `co.uk`.
- Non-ASCII host names are not converted; write them in their `xn--` form.
