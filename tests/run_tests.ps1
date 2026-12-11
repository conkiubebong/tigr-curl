# tests/run_tests.ps1 — build and run tigr-curl tests (Windows x64 native).
#
# Usage:
#   powershell -NoProfile -ExecutionPolicy Bypass -File tests\run_tests.ps1
#   powershell -NoProfile -ExecutionPolicy Bypass -File tests\run_tests.ps1 -Daomai path\to\daomai.exe
#   powershell -NoProfile -ExecutionPolicy Bypass -File tests\run_tests.ps1 -Net  # also run live network tests
#
# Note: tests are compiled to native .exe because tigr_curl uses @extern (WinHttp/libcurl FFI).

param(
    [string]$Daomai = $(if ($env:DAOMAI) { $env:DAOMAI } else { 'e:\github\Tigr\work\release\v0.2.4\payload\daomai.exe' }),
    [switch]$Net
)

$ErrorActionPreference = 'Stop'

$Root = Split-Path $PSScriptRoot -Parent
Set-Location $Root

if (-not (Test-Path $Daomai)) {
    Write-Error "daomai not found at: $Daomai`nPass -Daomai <path> to override."
    exit 1
}

Write-Host "=== tigr-curl tests ===" -ForegroundColor Cyan
Write-Host "daomai : $Daomai"
Write-Host "root   : $Root"

$Tmp = Join-Path ([IO.Path]::GetTempPath()) ('tigr-curl-tests-' + [Guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Force $Tmp | Out-Null

$Paths = @('--path', $Root, '--path', "$Root\tests")

$fail = 0

Write-Host ""
Write-Host "=== test_curl (structural, no network)"
& $Daomai build "tests\test_curl.tg" @Paths -o "$Tmp\test_curl.exe"
if ($LASTEXITCODE -ne 0) {
    Write-Host "BUILD FAILED" -ForegroundColor Red
    $fail++
} else {
    & "$Tmp\test_curl.exe"
    if ($LASTEXITCODE -ne 0) { $fail++ }
}

if ($Net) {
    Write-Host ""
    Write-Host "=== test_curl_net (live network, requires internet)"
    # Build a network test variant that enables the live tests
    $netTestSrc = Join-Path $Tmp 'test_curl_net.tg'
    @'
# Auto-generated network test entry point
import tigr_curl

_pass_count: int = 0
_fail_count: int = 0

def _check(cond: bool, msg: str) -> None:
    global _pass_count, _fail_count
    if cond:
        _pass_count += 1
        print("PASS  " + msg)
    else:
        _fail_count += 1
        print("FAIL  " + msg)

def _section(name: str) -> None:
    print("\n--- " + name + " ---")

def test_live_get(base_url: str) -> None:
    _section("Live GET " + base_url + "/get")
    resp: tigr_curl.CurlResponse = tigr_curl.curl_get(base_url + "/get", timeout_ms=15000)
    _check(resp.status == 200, "GET /get returns 200")
    _check(len(resp.body) > 0, "GET /get has non-empty body")
    _check(len(resp.headers) > 0, "GET /get returns headers")

def test_live_post(base_url: str) -> None:
    _section("Live POST " + base_url + "/post")
    body_bytes: list[u8] = [104, 101, 108, 108, 111]
    resp: tigr_curl.CurlResponse = tigr_curl.curl_post(base_url + "/post", body_bytes, timeout_ms=15000)
    _check(resp.status == 200, "POST /post returns 200")

def test_live_impersonate_chrome(base_url: str) -> None:
    _section("Live impersonate=chrome " + base_url + "/get")
    resp: tigr_curl.CurlResponse = tigr_curl.curl_get(base_url + "/get", timeout_ms=15000, impersonate="chrome")
    _check(resp.status == 200, "chrome impersonate GET returns 200")

def main() -> None:
    base: str = "https://httpbin.org"
    test_live_get(base)
    test_live_post(base)
    test_live_impersonate_chrome(base)
    total: int = _pass_count + _fail_count
    print("\nResults: " + str(_pass_count) + "/" + str(total) + " passed")
    if _fail_count > 0:
        print("FAILED")
    else:
        print("OK")
'@ | Set-Content $netTestSrc -Encoding utf8
    & $Daomai build $netTestSrc @Paths -o "$Tmp\test_curl_net.exe"
    if ($LASTEXITCODE -ne 0) {
        Write-Host "BUILD FAILED (net)" -ForegroundColor Red
        $fail++
    } else {
        & "$Tmp\test_curl_net.exe"
        if ($LASTEXITCODE -ne 0) { $fail++ }
    }
}

Remove-Item -Recurse -Force $Tmp -ErrorAction SilentlyContinue

Write-Host ""
if ($fail -gt 0) {
    Write-Host "FAILED: $fail test suite(s)" -ForegroundColor Red
    exit 1
} else {
    Write-Host "ALL PASSED" -ForegroundColor Green
    exit 0
}
