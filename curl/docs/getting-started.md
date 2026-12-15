# Getting started

## Install

```
daomai install tigr_curl
```

The module has no Tigr dependencies. On Windows it calls the system `winhttp.dll`. On Linux it needs `libcurl.so.4` and one extra file, described in [Platforms](platforms.md).

The calls use native code (`@extern`), so build the program and run the executable:

```
daomai build main.tg -o main.exe
```

## Imports

| Import | Status |
|---|---|
| `tigr_curl` | works with every release |
| `curl` | main name, same classes and functions; not in v0.1.3, comes with the next release |

Public names: `curl_get`, `curl_post`, `curl_request`, `curl_session`, `curl_version`, `CurlRequest`, `CurlResponse`, `CurlSession`.

The examples in these pages use `tigr_curl`, so they run on the released module too.

## GET

```tigr
from tigr_curl import curl_get, curl_version, CurlResponse

def main() -> None:
    print(curl_version())                 # tigr_curl/0.1.0 (windows) or (linux)
    resp: CurlResponse = curl_get("https://example.com/", timeout_ms=15000)
    print(str(resp.status))
    print(str(len(resp.body)) + " bytes")

main()
```

`curl_get(url, timeout_ms=30000, verify_tls=True, proxy="", impersonate="")`

`curl_version()` returns a fixed string naming the module backend. The `0.1.0` in it is not the installed release number, and it is not the WinHttp or libcurl version.

## POST

The body is a `list[u8]`. On Linux libcurl adds `Content-Type: application/x-www-form-urlencoded` to a request with a body; on Windows no `Content-Type` is added. Set it with a [`CurlRequest`](requests.md) when the server needs a particular one.

```tigr
from tigr_curl import curl_post, CurlResponse

def main() -> None:
    z: list[u8] = "hello".encode_utf8z()
    body: list[u8] = z[0:len(z) - 1]     # drop the NUL that encode_utf8z appends
    resp: CurlResponse = curl_post("https://httpbin.org/post", body)
    print(str(resp.status))
    print(resp.body.decode_utf8())

main()
```

`curl_post(url, body, timeout_ms=30000, verify_tls=True, proxy="", impersonate="")`

Next: [Requests](requests.md), [Responses and errors](responses-and-errors.md).
