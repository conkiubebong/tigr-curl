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

Write-Host ""
Write-Host "=== test_cookies (loopback test server, no internet)"
& $Daomai build "tests\test_cookies.tg" @Paths -o "$Tmp\test_cookies.exe"
if ($LASTEXITCODE -ne 0) {
    Write-Host "BUILD FAILED" -ForegroundColor Red
    $fail++
} else {
    $portFile = Join-Path $Tmp 'port.txt'
    $server = Start-Process powershell -PassThru -WindowStyle Hidden -ArgumentList @(
        '-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "`"$PSScriptRoot\test_server.ps1`"", '-PortFile', "`"$portFile`"")
    try {
        for ($i = 0; $i -lt 200 -and -not (Test-Path $portFile); $i++) { Start-Sleep -Milliseconds 100 }
        if (-not (Test-Path $portFile)) {
            Write-Host "TEST SERVER DID NOT START" -ForegroundColor Red
            $fail++
        } else {
            & "$Tmp\test_cookies.exe" (Get-Content $portFile)
            if ($LASTEXITCODE -ne 0) { $fail++ }
        }
    } finally {
        Stop-Process -Id $server.Id -Force -ErrorAction SilentlyContinue
    }
}

if ($Net) {
    Write-Host ""
    Write-Host "=== test_curl --net (live network, requires internet and httpbin.org)"
    if (Test-Path "$Tmp\test_curl.exe") {
        & "$Tmp\test_curl.exe" --net
        if ($LASTEXITCODE -ne 0) { $fail++ }
    } else {
        Write-Host "SKIPPED: test_curl did not build" -ForegroundColor Red
        $fail++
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
