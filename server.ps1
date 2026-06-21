# 윈도우 기본 탑재 .NET을 이용한 경량 HTTP 웹 서버 스크립트
$port = 8000
$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://localhost:$port/")
try {
    $listener.Start()
    Write-Host "--------------------------------------------------------"
    Write-Host " 보육 일지 도우미 웹 서버가 성공적으로 시작되었습니다!"
    Write-Host " 브라우저 주소창에 아래 주소를 입력하여 접속해 주세요:"
    Write-Host " http://localhost:$port/"
    Write-Host " (종료하려면 이 명령창을 닫거나 Ctrl+C를 누르세요)"
    Write-Host "--------------------------------------------------------"
    
    while ($listener.IsListening) {
        $context = $listener.GetContext()
        $request = $context.Request
        $response = $context.Response
        
        $urlPath = $request.Url.LocalPath
        if ($urlPath -eq "/") { $urlPath = "/index.html" }
        
        # 파일 경로 조합
        $filePath = Join-Path (Get-Location) $urlPath.Replace("/", "\")
        
        if (Test-Path $filePath -PathType Leaf) {
            $bytes = [System.IO.File]::ReadAllBytes($filePath)
            
            # 확장자별 Content-Type 설정
            $ext = [System.IO.Path]::GetExtension($filePath).ToLower()
            $contentType = "text/html; charset=utf-8"
            if ($ext -eq ".js") { $contentType = "application/javascript; charset=utf-8" }
            elseif ($ext -eq ".css") { $contentType = "text/css; charset=utf-8" }
            elseif ($ext -eq ".png") { $contentType = "image/png" }
            elseif ($ext -eq ".jpg" -or $ext -eq ".jpeg") { $contentType = "image/jpeg" }
            elseif ($ext -eq ".ico") { $contentType = "image/x-icon" }
            
            $response.ContentType = $contentType
            $response.ContentLength64 = $bytes.Length
            $response.OutputStream.Write($bytes, 0, $bytes.Length)
        } else {
            $response.StatusCode = 404
            $response.ContentType = "text/plain; charset=utf-8"
            $errBytes = [System.Text.Encoding]::UTF8.GetBytes("파일을 찾을 수 없습니다: $urlPath")
            $response.OutputStream.Write($errBytes, 0, $errBytes.Length)
        }
        $response.Close()
    }
} catch {
    Write-Error "서버 시작 중 오류가 발생했습니다: $_"
} finally {
    if ($listener.IsListening) { $listener.Stop() }
}
