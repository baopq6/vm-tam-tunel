# Thiet lap truy cap server vm-tam qua Cloudflare Tunnel (Windows).
# Chay 1 lan trong PowerShell. Sau do vao server chi can go:  ssh vfilms
$ErrorActionPreference = "Stop"
$HostAlias  = "vfilms"
$TunnelHost = "vfilms.peeklab.dev"
$SshUser    = "tam"

Write-Host "==> [1/3] Cai cloudflared..."
$cf = (Get-Command cloudflared -ErrorAction SilentlyContinue).Source
if ($cf) {
    Write-Host "    cloudflared da co: $cf"
} else {
    $dir = "$env:LOCALAPPDATA\cloudflared"
    New-Item -ItemType Directory -Force -Path $dir | Out-Null
    $cf = "$dir\cloudflared.exe"
    Write-Host "    Dang tai cloudflared.exe..."
    Invoke-WebRequest -Uri "https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-windows-amd64.exe" -OutFile $cf
    # Them vao PATH cua user
    $userPath = [Environment]::GetEnvironmentVariable("Path","User")
    if ($userPath -notlike "*$dir*") {
        [Environment]::SetEnvironmentVariable("Path", "$userPath;$dir", "User")
    }
    Write-Host "    Da cai: $cf"
}

Write-Host "==> [2/3] Cau hinh SSH..."
$sshDir = "$env:USERPROFILE\.ssh"
New-Item -ItemType Directory -Force -Path $sshDir | Out-Null
$cfgPath = "$sshDir\config"
if (-not (Test-Path $cfgPath)) { New-Item -ItemType File -Path $cfgPath | Out-Null }
$cfg = Get-Content $cfgPath -Raw -ErrorAction SilentlyContinue
if ($cfg -match "(?m)^Host\s+$HostAlias\s*$") {
    Write-Host "    Da co muc '$HostAlias' — bo qua."
} else {
    $block = @"

Host $HostAlias
    HostName $TunnelHost
    User $SshUser
    ProxyCommand `"$cf`" access ssh --hostname %h
"@
    Add-Content -Path $cfgPath -Value $block -Encoding utf8
    Write-Host "    Da them muc '$HostAlias'."
}

Write-Host "==> [3/3] Xong!"
Write-Host ""
Write-Host "    MO MOT CUA SO PowerShell MOI, roi go:   ssh $HostAlias"
Write-Host "    (Dang nhap bang SSH key cua ban. User la '$SshUser', co quyen sudo.)"
