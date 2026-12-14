# Troubleshooting

| Symptom | Cause and fix |
|---|---|
| `status` is `-1` | no response: host name, connection, certificate, timeout or URL. The error code is [not exposed](responses-and-errors.md#failures). Check the URL has `http://` or `https://`. |
| `-1` on Linux only when `impersonate` is set | the [presets fail](tls-and-impersonation.md#browser-presets) on Linux; leave `impersonate` empty |
| `-1` on Linux with your own `ciphers` | remove the [`TLS_...` names](tls-and-impersonation.md#cipher-list) |
| `trap: native DLL calls (@extern) are not supported on Linux` | the [Linux selector file](platforms.md#selecting-the-linux-backend) is missing |
| session stays logged out after a login redirect | cookies of [redirect responses are not stored](sessions.md#limits-of-the-cookie-jar) |
| a header lookup fails | lookup is [case-sensitive](responses-and-errors.md#headers) |
| `ValueError` for a Windows URL | the port is not a number, or the URL contains `user:password@`; neither is supported |
