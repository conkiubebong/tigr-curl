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
| `tigr_curl/curl_core.tg` | request, response, session, presets, cookies |
| `tigr_curl/curl_win.tg` | WinHttp backend |
| `tigr_curl/curl_linux.tg` | libcurl backend |
| `tigr_curl_sys/__init__.tg` | default backend selection (Windows) |

Both backends export `CURL_SYS_NAME` and `curl_sys_do(...)`, which returns `0` when a response was received and a negative error code otherwise. `curl_core` turns any non-zero value into `status == -1`.

## Tests

```
powershell -NoProfile -ExecutionPolicy Bypass -File tests\run_tests.ps1 -Daomai <path to daomai.exe>
```

This builds and runs `tests/test_curl.tg`, which makes no network requests. The test prints `FAILED` or `OK` in its output; read it, not only the runner's exit status.

The live network checks in that file are the function `run_network`; uncomment its call in `main` to run them against `httpbin.org`. The runner's `-Net` switch currently builds a program that never calls its `main`, so it runs no checks.

See also the [module map](../MODULE_MAP.md).
