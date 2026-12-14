# Responses and errors

## `CurlResponse`

| Field | Meaning |
|---|---|
| `status: int` | HTTP status code, or `-1` when no response was received |
| `url: str` | the URL of this response: the final one after redirects |
| `headers: dict[str, str]` | response headers |
| `body: list[u8]` | the whole body, held in memory |
| `encoding: str` | charset from `Content-Type`, `"utf-8"` when none is given |

## Failures

A failed request returns `status == -1` with empty `url`, `headers`, `body` and `encoding`. The WinHttp or libcurl error code is not exposed, so a bad host name, a refused certificate and a timeout look the same.

HTTP errors such as 404 or 500 are ordinary responses with that status.

```tigr
from tigr_curl import curl_get, CurlResponse

def main() -> None:
    resp: CurlResponse = curl_get("https://no-such-host.invalid/", timeout_ms=5000)
    if resp.status == -1:
        print("no response")
    elif resp.status >= 400:
        print("HTTP error " + str(resp.status))
    else:
        print("ok")

main()
```

## Headers

Keys keep the spelling the server sent and lookup is case-sensitive; over HTTP/2 names are lower case. When a header occurs several times, only the last value is kept.

```tigr
from tigr_curl import curl_get, CurlResponse

def main() -> None:
    resp: CurlResponse = curl_get("https://example.com/")
    for name in resp.headers.keys():
        if name.lower() == "content-type":
            print(resp.headers[name])
    print(resp.encoding)

main()
```

## Text

`encoding` is only a label: the module does not convert the body. It is lower-cased and any quotes around the value are kept. For UTF-8 content use `resp.body.decode_utf8()`.

The body has no size limit, and there is no streaming interface.
