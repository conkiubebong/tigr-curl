# Architecture

```mermaid
flowchart LR
    A[curl] --> B[tigr_curl]
    B --> C[curl_core]
    C --> D[tigr_curl_sys]
    D --> E[curl_win: winhttp.dll]
    D -. local selector file .-> F[curl_linux: libcurl.so.4]
```

| File | Content |
|---|---|
| `curl/__init__.tg` | main import, re-exports `tigr_curl` |
| `tigr_curl/__init__.tg` | public re-exports |
| `tigr_curl/curl_core.tg` | request, response, session, presets, redirects, cookie choice |
| `tigr_curl/curl_cookies.tg` | URL parsing and resolution, `Set-Cookie` parsing and matching |
| `tigr_curl/curl_win.tg` | WinHttp backend |
| `tigr_curl/curl_linux.tg` | libcurl backend |
| `tigr_curl_sys/__init__.tg` | default backend selection (Windows) |

`curl_core` follows redirects itself, one `curl_sys_do` call per hop with `follow_redirects=False`, so that cookies and headers are chosen for each URL.

Both backends export `CURL_SYS_NAME` and `curl_sys_do(...)`, which returns `0` when a response was received and a negative error code otherwise. `curl_core` turns any non-zero value into `status == -1`.

## Tests

```
powershell -NoProfile -ExecutionPolicy Bypass -File tests\run_tests.ps1 -Daomai <path to daomai.exe>
```

This builds and runs `tests/test_curl.tg`, which makes no network requests, and `tests/test_cookies.tg`, which uses the local server `tests/test_server.ps1` (loopback only). The runner exits with a non-zero status when a check fails.

Add `-Net` to also run the live checks against `httpbin.org`.

See also the [module map](../MODULE_MAP.md).
