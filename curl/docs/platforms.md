# Platforms

| Platform | Backend | Status |
|---|---|---|
| Windows x64 | `winhttp.dll` | release-verified target (`verified_targets` in `update.json`); default |
| Linux x64 | `libcurl.so.4` | not a release-verified target; needs the selector file below; [presets fail](tls-and-impersonation.md) |
| Android ARM64 | none | not supported |

## Selecting the Linux backend

The backend comes from the `tigr_curl_sys` import. The installed one selects Windows. For Linux, create a file named `tigr_curl_sys.tg` next to your program with this line:

```text
from tigr_curl.curl_linux import *
```

It takes precedence over the installed module. Then build:

```
daomai build main.tg --target=linux -o main
```

Without the file a Linux build succeeds, but the first request stops with `trap: native DLL calls (@extern) are not supported on Linux`.

Because the file sits next to the program, remove or rename it before building the same directory for Windows.

## Differences

| | Windows | Linux |
|---|---|---|
| URL schemes | `http`, `https` only; anything else gives `-1` | what libcurl accepts; `example.com` without a scheme is requested over HTTP |
| Credentials in the URL (`user:password@host`) | not supported | handled by libcurl |
| `User-Agent` | `tigr-curl/0.1.0` | none added by this module |
| `Content-Type` for a body, when not set | none | `application/x-www-form-urlencoded` |
| Timeout | per phase | whole transfer |
| Temporary files | none | response headers and body pass through files in `/tmp`, removed afterwards |

TLS differences are in [TLS and impersonation](tls-and-impersonation.md).
