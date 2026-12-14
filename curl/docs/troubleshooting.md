# Troubleshooting

| Symptom | Cause and fix |
|---|---|
| `status` is `-1` | no response: host name, connection, certificate, timeout or URL. The error code is [not exposed](responses-and-errors.md#failures). Check the URL has `http://` or `https://`. |
| `-1` on Windows 10 with `tls_min = "1.3"` | Windows 10 has no [TLS 1.3](tls-and-impersonation.md#minimum-tls-version) in WinHttp |
| `-1` on Linux with your own `ciphers` | libcurl rejected the [list](tls-and-impersonation.md#cipher-list) or no cipher in it matches the server |
| `trap: native DLL calls (@extern) are not supported on Linux` | the [Linux selector file](platforms.md#selecting-the-linux-backend) is missing |
| a cookie or `Authorization` header is missing after a redirect | the target is [another host](requests.md#redirects), or outside the cookie's [scope](sessions.md#which-cookies-are-sent) |
| a header lookup fails | lookup is [case-sensitive](responses-and-errors.md#headers) |
| `ValueError` for a Windows URL | the port is not a number, or the URL contains `user:password@`; neither is supported |
