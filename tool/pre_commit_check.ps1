# OpenSentinel Pre-Commit & Pre-Push Quality & Security Gate
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host " OpenSentinel Pre-Commit / Pre-Push Gate " -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan

# 1. Secret & Sensitive File Leakage Check
Write-Host "`n[1/4] Checking Git Status for sensitive leaks..." -ForegroundColor Yellow
$staged = git diff --cached --name-only
$sensitivePatterns = @('\.env', '\.pem$', '\.key$', '\.keystore$', '\.jks$', 'key\.properties$', 'local\.properties$', 'google-services\.json$', '\.mp4$', '\.h264$', '\.db$', '\.sqlite$', '\.codegraph', 'graphify-out')

foreach ($file in $staged) {
    foreach ($pattern in $sensitivePatterns) {
        if ($file -match $pattern) {
            Write-Host "❌ BLOCKED: Staged sensitive/evidence file detected: $file" -ForegroundColor Red
            exit 1
        }
    }
}
Write-Host "✅ Git staging clean: No secrets or evidence files detected." -ForegroundColor Green

# 2. Zero-Cloud Guarantee Check
Write-Host "`n[2/4] Verifying Zero-Cloud & LAN-only WebRTC..." -ForegroundColor Yellow
$webrtcSource = Get-Content "lib/features/streaming/data/datasources/webrtc_media_data_source.dart" -Raw
if ($webrtcSource -match "stun:" -or $webrtcSource -match "turn:") {
    Write-Host "❌ BLOCKED: STUN/TURN cloud servers detected in webrtc_media_data_source.dart!" -ForegroundColor Red
    exit 1
}
Write-Host "✅ Zero-Cloud verified: iceServers is strictly LAN-only." -ForegroundColor Green

# 3. Flutter Analyze
Write-Host "`n[3/4] Running flutter analyze..." -ForegroundColor Yellow
flutter analyze
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ BLOCKED: flutter analyze failed with errors/warnings!" -ForegroundColor Red
    exit 1
}
Write-Host "✅ Flutter analyze passed (0 errors, 0 warnings)." -ForegroundColor Green

# 4. Flutter Test
Write-Host "`n[4/4] Running flutter test --no-pub..." -ForegroundColor Yellow
flutter test --no-pub
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ BLOCKED: flutter test failed!" -ForegroundColor Red
    exit 1
}
Write-Host "✅ All unit tests passed!" -ForegroundColor Green

Write-Host "`n🎉 Quality & Security Gate PASSED! Ready to commit/push." -ForegroundColor Cyan
exit 0
