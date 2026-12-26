# 番茄CLI Windows PowerShell 一键安装脚本
$ErrorActionPreference = "Stop"

$BaseUrl = if ($env:FANQIE_BASE_URL) { $env:FANQIE_BASE_URL } else { "https://api.fanqiecli.com/api/cli/releases" }
$InstallDir = if ($env:FANQIE_INSTALL_DIR) { $env:FANQIE_INSTALL_DIR } else { Join-Path $env:LOCALAPPDATA "fanqie\bin" }

$RawArch = $env:PROCESSOR_ARCHITECTURE
$Arch = "amd64"
if ($RawArch -eq "ARM64") {
  Write-Host "-> 检测到平台: windows/arm64（使用兼容的 windows/amd64 二进制）"
} else {
  Write-Host "-> 检测到平台: windows/$Arch"
}

$BinName = "fanqie-windows-$Arch.exe"
$DownloadUrl = "$($BaseUrl.TrimEnd('/'))/$BinName"
$TargetPath = Join-Path $InstallDir "fanqie.exe"
$TmpDir = Join-Path ([System.IO.Path]::GetTempPath()) ("fanqie-install-" + [System.Guid]::NewGuid().ToString("N"))
$TmpBin = Join-Path $TmpDir $BinName
$TmpSha = Join-Path $TmpDir "$BinName.sha256"

Write-Host "使用统计默认开启。可运行 fanqie telemetry off 关闭，或在安装前设置 DO_NOT_TRACK=1。"
Write-Host "-> 正在下载: $DownloadUrl"

New-Item -ItemType Directory -Force -Path $TmpDir | Out-Null
try {
  $BinaryUrl = if ($env:FANQIE_BASE_URL) { $DownloadUrl } else { "${DownloadUrl}?v=1.5.0" }
  Invoke-WebRequest -Uri $BinaryUrl -OutFile $TmpBin -UseBasicParsing

  Invoke-WebRequest -Uri "$DownloadUrl.sha256" -OutFile $TmpSha -UseBasicParsing
  $Expected = ((Get-Content -LiteralPath $TmpSha -Raw).Trim() -split "\s+")[0]
  if ($Expected -notmatch '^[a-fA-F0-9]{64}$') {
    throw "SHA256 格式无效，已中止安装。"
  }
  if (Get-Command Get-FileHash -ErrorAction SilentlyContinue) {
    $Actual = (Get-FileHash -LiteralPath $TmpBin -Algorithm SHA256).Hash
  } else {
    # Some Windows PowerShell installations lack Get-FileHash.
    $Sha = [System.Security.Cryptography.SHA256]::Create()
    try {
      $Stream = [System.IO.File]::OpenRead($TmpBin)
      try {
        $Actual = [System.BitConverter]::ToString($Sha.ComputeHash($Stream)).Replace("-", "")
      } finally {
        $Stream.Dispose()
      }
    } finally {
      $Sha.Dispose()
    }
  }
  if ($Expected -ne $Actual) {
    throw "SHA256 校验失败，已中止安装。"
  }
  Write-Host "-> SHA256 校验通过"

  New-Item -ItemType Directory -Force -Path $InstallDir | Out-Null
  $Backup = Join-Path $TmpDir "previous.exe"
  if (Test-Path -LiteralPath $TargetPath -PathType Container) {
    throw "目标路径是目录，已中止安装。"
  }
  if (Test-Path -LiteralPath $TargetPath) {
    Copy-Item -LiteralPath $TargetPath -Destination $Backup
  }
  Move-Item -Force -LiteralPath $TmpBin -Destination $TargetPath
  $OldInstallCheck = $env:FANQIE_INSTALL_CHECK
  try {
    $env:FANQIE_INSTALL_CHECK = "1"
    $CliVersion = & $TargetPath --version
    if ($LASTEXITCODE -ne 0 -or "$CliVersion" -notmatch '^fanqie [0-9]+[.][0-9]+[.][0-9]+$') {
      throw "版本检查失败"
    }
  } catch {
    if (Test-Path -LiteralPath $Backup) {
      Move-Item -Force -LiteralPath $Backup -Destination $TargetPath
    } else {
      Remove-Item -Force -LiteralPath $TargetPath
    }
    throw "启动验证失败，已撤销本次安装。$_"
  } finally {
    $env:FANQIE_INSTALL_CHECK = $OldInstallCheck
  }
} finally {
  Remove-Item -Recurse -Force -ErrorAction SilentlyContinue $TmpDir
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

Write-Host "-> 安装完成: $TargetPath ($CliVersion)"
Write-Host ""
Write-Host "快速体验："
Write-Host '  fanqie search "异兽迷城" --pick'
Write-Host "  fanqie skill --install claude   # 或 antigravity / codex / cursor"
