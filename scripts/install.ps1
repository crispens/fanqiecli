# 番茄CLI Windows PowerShell 一键安装脚本
# 用法：
#   irm https://api.fanqiecli.com/api/cli/install.ps1 | iex
$ErrorActionPreference = "Stop"

$BaseUrl = if ($env:FANQIE_BASE_URL) { $env:FANQIE_BASE_URL } else { "https://api.fanqiecli.com/api/cli/releases" }
$InstallDir = if ($env:FANQIE_INSTALL_DIR) { $env:FANQIE_INSTALL_DIR } else { Join-Path $env:LOCALAPPDATA "fanqie\bin" }

$Arch = switch ($env:PROCESSOR_ARCHITECTURE) {
  "ARM64" { "arm64" }
  "AMD64" { "amd64" }
  default { "amd64" }
}

$BinName = "fanqie-windows-$Arch.exe"
$DownloadUrl = "$($BaseUrl.TrimEnd('/'))/$BinName"
$TargetPath = Join-Path $InstallDir "fanqie.exe"

Write-Host "-> 检测到平台: windows/$Arch"
Write-Host "使用统计默认开启。可运行 fanqie telemetry off 关闭，或在安装前设置 DO_NOT_TRACK=1。"
Write-Host "-> 正在下载: $DownloadUrl"

New-Item -ItemType Directory -Force -Path $InstallDir | Out-Null
try {
  Invoke-WebRequest -Uri $DownloadUrl -OutFile $TargetPath -UseBasicParsing
} catch {
  Write-Error "下载失败：当前分发源尚未提供 $BinName 二进制包。请访问 https://fanqiecli.com/cli 查看可用构建。"
  exit 1
}

# 写入用户级 PATH（不重复添加）
$UserPath = [Environment]::GetEnvironmentVariable("Path", "User")
if (-not $UserPath) { $UserPath = "" }
$Parts = $UserPath -split ";" | Where-Object { $_ -ne "" }
if ($Parts -notcontains $InstallDir) {
  $NewPath = ($Parts + $InstallDir) -join ";"
  [Environment]::SetEnvironmentVariable("Path", $NewPath, "User")
  Write-Host "-> 已将 $InstallDir 添加至用户 PATH"
}
if (($env:Path -split ";") -notcontains $InstallDir) {
  $env:Path = "$InstallDir;$env:Path"
}

Write-Host "-> 安装完成: $TargetPath"
$OldInstallCheck = $env:FANQIE_INSTALL_CHECK
try {
  $env:FANQIE_INSTALL_CHECK = "1"
  & $TargetPath --version
} finally {
  $env:FANQIE_INSTALL_CHECK = $OldInstallCheck
}

Write-Host ""
Write-Host "快速体验："
Write-Host '  fanqie search "十日终焉" --pick'
Write-Host "  fanqie skill --install claude   # 或 antigravity / codex / cursor"
