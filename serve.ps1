# Zero-dependency static server for the mosaic tool.
# Uses only Windows built-in PowerShell. No Node/Python needed.
# Usage: powershell -NoProfile -ExecutionPolicy Bypass -File serve.ps1 [port]
param([int]$Port = 8000)

$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent $MyInvocation.MyCommand.Path

$mime = @{
  '.html' = 'text/html; charset=utf-8'
  '.js'   = 'text/javascript; charset=utf-8'
  '.mjs'  = 'text/javascript; charset=utf-8'
  '.css'  = 'text/css; charset=utf-8'
  '.json' = 'application/json; charset=utf-8'
  '.wasm' = 'application/wasm'
  '.onnx' = 'application/octet-stream'
  '.png'  = 'image/png'
  '.jpg'  = 'image/jpeg'
  '.jpeg' = 'image/jpeg'
  '.webp' = 'image/webp'
  '.svg'  = 'image/svg+xml'
  '.ico'  = 'image/x-icon'
}

$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://localhost:$Port/")
$listener.Prefixes.Add("http://127.0.0.1:$Port/")
try {
  $listener.Start()
} catch {
  Write-Host ''
  Write-Host "  FAILED: cannot listen on port $Port." -ForegroundColor Red
  Write-Host "  Maybe another program is using it. Try another port:" -ForegroundColor Yellow
  Write-Host "    powershell -NoProfile -ExecutionPolicy Bypass -File serve.ps1 8010"
  Write-Host ''
  Read-Host 'Press Enter to close'
  exit 1
}

Write-Host ''
Write-Host '  Mosaic tool is running' -ForegroundColor Green
Write-Host "  Open in browser: http://127.0.0.1:$Port/"
Write-Host ''
Write-Host '  Close this window to stop the server.'
Write-Host ''

try { Start-Process "http://127.0.0.1:$Port/" } catch {}

while ($listener.IsListening) {
  try {
    $ctx = $listener.GetContext()
  } catch {
    break
  }
  $req = $ctx.Request
  $res = $ctx.Response
  try {
    $pathPart = [System.Uri]::UnescapeDataString($req.Url.AbsolutePath)
    if ($pathPart -eq '/' -or $pathPart -eq '') { $pathPart = '/index.html' }
    $rel = $pathPart.TrimStart('/').Replace('/', [System.IO.Path]::DirectorySeparatorChar)
    $full = [System.IO.Path]::GetFullPath((Join-Path $Root $rel))

    if (-not $full.StartsWith($Root, [System.StringComparison]::OrdinalIgnoreCase)) {
      $res.StatusCode = 403
      $body = [System.Text.Encoding]::UTF8.GetBytes('forbidden')
    } elseif (-not (Test-Path $full -PathType Leaf)) {
      $res.StatusCode = 404
      $body = [System.Text.Encoding]::UTF8.GetBytes('404 not found')
    } else {
      $ext = [System.IO.Path]::GetExtension($full).ToLower()
      $ct = $mime[$ext]
      if (-not $ct) { $ct = 'application/octet-stream' }
      $res.StatusCode = 200
      $res.ContentType = $ct
      $body = [System.IO.File]::ReadAllBytes($full)
    }

    $res.Headers['cache-control'] = 'no-cache'
    $res.Headers['cross-origin-opener-policy'] = 'same-origin'
    $res.Headers['cross-origin-embedder-policy'] = 'require-corp'
    $res.Headers['cross-origin-resource-policy'] = 'cross-origin'
    $res.ContentLength64 = $body.Length
    if ($req.HttpMethod -ne 'HEAD') {
      $res.OutputStream.Write($body, 0, $body.Length)
    }
  } catch {
    try { $res.StatusCode = 500 } catch {}
  } finally {
    try { $res.OutputStream.Close() } catch {}
    try { $res.Close() } catch {}
  }
}
