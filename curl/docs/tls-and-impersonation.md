# TLS and impersonation

What each setting does in the current source, checked on the systems listed in the [index](README.md).

| Setting | Windows (WinHttp) | Linux (libcurl, OpenSSL) |
|---|---|---|
| `verify_tls = False` | works | works |
| `tls_min = "1.3"` | **no effect**: connected with TLS 1.2 | no visible difference: the server already negotiated TLS 1.3 |
| `ciphers` | ignored | TLS 1.2 names are accepted; a `TLS_...` name makes the request fail |
| `alpn` | ignored | ignored |
| `http_version = "2"` | **no effect**: stayed on HTTP/1.1 | works |
| `impersonate` | **no visible effect** | **request fails** (`status == -1`) |

Do not rely on `tls_min` to enforce a minimum TLS version, and do not rely on `impersonate` to look like a browser.

## Certificate checks

Certificates are verified by default. `verify_tls=False` turns the checks off; use it only for testing.

```tigr
from tigr_curl import curl_get

def main() -> None:
    print(str(curl_get("https://expired.badssl.com/").status))                    # -1
    print(str(curl_get("https://expired.badssl.com/", verify_tls=False).status))  # 200

main()
```

## Minimum TLS version

`tls_min` accepts `"1.2"`, `"1.3"` or `""`. On Linux any other non-empty value counts as `"1.2"`. On Windows the backend asks WinHttp for it but does not check whether the option was accepted.

## Cipher list

`ciphers` is a colon-separated OpenSSL-style list, used on Linux only. Names starting with `TLS_` are passed to a separate libcurl option; in the current source that fails, so give TLS 1.2 names only.

## HTTP version

On Linux `http_version = "2"` asks for HTTP/2 and any other value asks for HTTP/1.1. On Windows the backend requests HTTP/2 through a WinHttp option but ignores the result, and the connections observed stayed on HTTP/1.1.

## Browser presets

`impersonate` accepts `"chrome"`, `"edge"` or `"firefox"` in any letter case. `""`, `"none"` and unknown names do nothing. A preset sets `tls_min = "1.2"`, a cipher list, `alpn = ["h2", "http/1.1"]` and, when empty, `http_version = "2"`. `edge` is the same as `chrome`. It changes no request headers, including `User-Agent`.

- Windows: WinHttp takes no cipher list, and neither the TLS fingerprint (JA3) nor the HTTP version changes.
- Linux: the preset's cipher list contains `TLS_...` names, so the request fails as described under [Cipher list](#cipher-list).

To set a browser `User-Agent`, add it to `req.headers`. That changes the header only, not the TLS fingerprint.
