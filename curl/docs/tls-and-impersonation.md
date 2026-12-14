# TLS and impersonation

What each setting does in the current source, checked on the systems listed in the [index](README.md).

| Setting | Windows (WinHttp) | Linux (libcurl, OpenSSL) |
|---|---|---|
| `verify_tls = False` | works | works |
| `tls_min = "1.3"` | applied; on Windows 10 the request fails (`-1`) | works |
| `ciphers` | ignored | works |
| `alpn` | ignored | ignored |
| `http_version = "2"` | offers HTTP/2 | offers HTTP/2 |
| `impersonate` | TLS 1.2 minimum and HTTP/2 only | also sets the cipher list |

**No preset makes this module look like a browser.** `curl_cffi` uses a patched libcurl (curl-impersonate); the stock WinHttp and libcurl used here cannot reproduce a browser's TLS or HTTP/2 fingerprint.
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

`tls_min` accepts `"1.2"`, `"1.3"` or `""` (the system default). Any other value gives `status == -1` without sending anything, and so does a minimum the backend cannot apply. WinHttp on Windows 10 cannot connect with TLS 1.3.

## Cipher list

`ciphers` is a colon-separated OpenSSL-style list, used on Linux only. Names starting with `TLS_` select the TLS 1.3 suites, the others the TLS 1.2 ones. A list libcurl rejects gives `status == -1`.

## HTTP version

`http_version = "2"` offers HTTP/2; the server may still choose HTTP/1.1. On Linux any other value asks for HTTP/1.1. On Windows any other value leaves WinHttp's default.

## Browser presets

`impersonate` accepts `"chrome"`, `"edge"` or `"firefox"` in any letter case. `""`, `"none"` and unknown names do nothing (`curl_cffi` raises an error for an unknown name). A preset sets `tls_min = "1.2"` when it is empty, a cipher list, `alpn = ["h2", "http/1.1"]` and, when empty, `http_version = "2"`. `edge` is the same as `chrome`. It changes no request headers, including `User-Agent`, whereas `curl_cffi` also sends the browser's default headers.

- Windows: WinHttp takes no cipher list, so the TLS fingerprint (JA3) stays that of Windows.
- Linux: the cipher list is applied. Extension order, curves, GREASE and HTTP/2 settings stay those of the installed libcurl and OpenSSL.

To set a browser `User-Agent`, add it to `req.headers`. That changes the header only, not the TLS fingerprint.
