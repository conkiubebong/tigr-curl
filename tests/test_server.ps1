# tests/test_server.ps1 - loopback HTTP server for the cookie and redirect tests.
# Listens on 127.0.0.1 and ::1, so "127.0.0.1" and "localhost" are two different hosts
# served by one process. It also answers as an HTTP proxy, so tests reach made-up hosts such as
# a.example.test without DNS. Writes the port number to -PortFile and runs until killed.
#
#   /echo                            body: method, path, selected request headers, body
#   /any/path?sc=<cookie>&sc=...     answers 200 with one Set-Cookie per "sc", body as /echo
#   /...?code=302&to=<url>&sc=...    answers with that redirect status and Location

param([Parameter(Mandatory = $true)][string]$PortFile)

$ErrorActionPreference = 'Stop'

$v4 = New-Object Net.Sockets.TcpListener([Net.IPAddress]::Loopback, 0)
$v4.Start()
$port = $v4.LocalEndpoint.Port
$listeners = @($v4)
try {
    $v6 = New-Object Net.Sockets.TcpListener([Net.IPAddress]::IPv6Loopback, $port)
    $v6.Start()
    $listeners += $v6
} catch {}

Set-Content -Path $PortFile -Value $port -Encoding ascii

$latin1 = [Text.Encoding]::GetEncoding(28591)

function Read-Request($stream) {
    $head = New-Object Text.StringBuilder
    while (-not $head.ToString().EndsWith("`r`n`r`n")) {
        $b = $stream.ReadByte()
        if ($b -lt 0) { return $null }
        [void]$head.Append([char]$b)
    }
    $lines = $head.ToString() -split "`r`n"
    $first = $lines[0] -split ' '
    $headers = @{}
    foreach ($line in $lines[1..($lines.Length - 1)]) {
        $col = $line.IndexOf(':')
        if ($col -le 0) { continue }
        $name = $line.Substring(0, $col).Trim().ToLowerInvariant()
        $value = $line.Substring($col + 1).Trim()
        if ($headers.ContainsKey($name)) { $headers[$name] += " | $value" } else { $headers[$name] = $value }
    }
    $body = ''
    $n = 0
    if ($headers.ContainsKey('content-length')) { $n = [int]$headers['content-length'] }
    for ($i = 0; $i -lt $n; $i++) { $body += [char]$stream.ReadByte() }
    return @{ Method = $first[0]; Target = $first[1]; Headers = $headers; Body = $body }
}

while ($true) {
    $idle = $true
    foreach ($listener in $listeners) {
        if (-not $listener.Pending()) { continue }
        $idle = $false
        $client = $listener.AcceptTcpClient()
        try {
            $client.ReceiveTimeout = 5000
            $stream = $client.GetStream()
            $req = Read-Request $stream
            if ($null -eq $req) { continue }
            # A proxied request has an absolute URL as its target: keep the path only.
            $path, $query = ($req.Target -replace '^https?://[^/?]*', '') -split '\?', 2
            $code = '200'
            $extra = ''
            if ($query) {
                foreach ($pair in $query -split '&') {
                    $key, $val = $pair -split '=', 2
                    $val = [Uri]::UnescapeDataString([string]$val)
                    if ($key -eq 'sc') { $extra += "Set-Cookie: $val`r`n" }
                    if ($key -eq 'code') { $code = $val }
                    if ($key -eq 'to') { $extra += "Location: $val`r`n" }
                }
            }
            $text = "method=$($req.Method);`npath=$path;`n"
            foreach ($name in 'host', 'cookie','authorization', 'x-trace', 'content-type') {
                $text += "$name=$($req.Headers[$name]);`n"
            }
            $text += "body=$($req.Body);`n"
            $payload = $latin1.GetBytes($text)
            $head = "HTTP/1.1 $code X`r`n${extra}Content-Type: text/plain`r`nContent-Length: $($payload.Length)`r`nConnection: close`r`n`r`n"
            $bytes = $latin1.GetBytes($head)
            $stream.Write($bytes, 0, $bytes.Length)
            if ($req.Method -ne 'HEAD') { $stream.Write($payload, 0, $payload.Length) }
            $stream.Flush()
        } catch {
            Write-Warning $_
        } finally {
            $client.Close()
        }
    }
    if ($idle) { Start-Sleep -Milliseconds 5 }
}
