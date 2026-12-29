Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()

$ErrorActionPreference = 'Stop'
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$zipPath = Get-ChildItem -Path $scriptDir -Filter 'VeloScaler-*.zip' -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending | Select-Object -First 1
$localDll = Join-Path $scriptDir 'OptiScaler.dll'

# Detect primary discrete GPU
$gpus = @(Get-CimInstance Win32_VideoController -ErrorAction SilentlyContinue | Where-Object { $_.Name -and $_.Name -notmatch 'Basic Display|Virtual|Indirect' })
$primaryGpu = $gpus | Where-Object { $_.Name -match 'RTX|GTX|Radeon|RX |Arc ' } | Select-Object -First 1
if (-not $primaryGpu) { $primaryGpu = $gpus | Select-Object -First 1 }
$gpuName = if ($primaryGpu) { $primaryGpu.Name } else { "Unknown GPU" }

$gpuVendor = "other"
if ($gpuName -match 'NVIDIA|GeForce|RTX|GTX') { $gpuVendor = "nvidia" }
elseif ($gpuName -match 'AMD|Radeon|RX ') { $gpuVendor = "amd" }
elseif ($gpuName -match 'Intel|Arc ') { $gpuVendor = "intel" }

$recText = switch ($gpuVendor) {
    "nvidia" {
        "Detected NVIDIA GPU: $gpuName`r`nRecommended: dxgi.dll  |  FakeNVAPI: OFF  |  DXGI Spoofing: OFF`r`nTip: Keep Spoofing OFF so native DLSS, Ray Reconstruction & Frame Gen work normally. Enable 'FSR 4 INT8' only if testing FSR 4 on RTX."
    }
    "amd" {
        "Detected AMD GPU: $gpuName`r`nRecommended: dxgi.dll  |  FakeNVAPI: ON  |  DXGI Spoofing: ON (if DLSS option is hidden)`r`nTip: Use FSR 4 FP8 on RDNA 4, or INT8 on RDNA 3."
    }
    "intel" {
        "Detected Intel GPU: $gpuName`r`nRecommended: dxgi.dll  |  FakeNVAPI: ON  |  DXGI Spoofing: ON (if DLSS option is hidden)`r`nTip: Native XeSS upscaling gives best quality on Intel Arc."
    }
    default {
        "Detected GPU: $gpuName`r`nRecommended: dxgi.dll (try winmm.dll or version.dll if a game crashes on startup)."
    }
}

# Check for nvngx_dlssnr.dll in Kestrel Vault
$vaultNrRoot = Join-Path $env:LOCALAPPDATA 'Kestrel Launcher\data\vault\dlss'
$nrFound = if (Test-Path -LiteralPath $vaultNrRoot) {
    Get-ChildItem -Path $vaultNrRoot -Recurse -Filter 'nvngx_dlssnr.dll' -ErrorAction SilentlyContinue |
        Where-Object { $_.Length -gt 1MB } | Sort-Object LastWriteTime -Descending | Select-Object -First 1
} else { $null }

# Build sleek dark Form
$bg = [System.Drawing.Color]::FromArgb(19, 20, 23)
$card = [System.Drawing.Color]::FromArgb(27, 28, 33)
$fg = [System.Drawing.Color]::FromArgb(240, 242, 247)
$muted = [System.Drawing.Color]::FromArgb(150, 158, 172)
$accent = [System.Drawing.Color]::FromArgb(255, 107, 74)

$form = New-Object System.Windows.Forms.Form
$form.Text = "VeloScaler v0.1.0-alpha — Guided Installer"
$form.Size = New-Object System.Drawing.Size(640, 560)
$form.StartPosition = 'CenterScreen'
$form.FormBorderStyle = 'FixedDialog'
$form.MaximizeBox = $false
$form.BackColor = $bg
$form.ForeColor = $fg
$form.Font = New-Object System.Drawing.Font('Segoe UI', 9.5)

$lblTitle = New-Object System.Windows.Forms.Label
$lblTitle.Text = "VeloScaler v0.1.0-alpha"
$lblTitle.Font = New-Object System.Drawing.Font('Segoe UI', 16, [System.Drawing.FontStyle]::Bold)
$lblTitle.ForeColor = $accent
$lblTitle.Location = New-Object System.Drawing.Point(22, 16)
$lblTitle.AutoSize = $true
$form.Controls.Add($lblTitle)

$lblSub = New-Object System.Windows.Forms.Label
$lblSub.Text = "OptiScaler fork with grouped DLSS presets, FSR 4 (incl. RTX), XeSS & opt-in DLSS 5 NR"
$lblSub.ForeColor = $muted
$lblSub.Location = New-Object System.Drawing.Point(24, 48)
$lblSub.AutoSize = $true
$form.Controls.Add($lblSub)

# GPU Recommendation Box
$grpGpu = New-Object System.Windows.Forms.GroupBox
$grpGpu.Text = "GPU Guide & Recommended Settings"
$grpGpu.ForeColor = $accent
$grpGpu.BackColor = $card
$grpGpu.Location = New-Object System.Drawing.Point(22, 78)
$grpGpu.Size = New-Object System.Drawing.Size(580, 92)
$form.Controls.Add($grpGpu)

$lblGpu = New-Object System.Windows.Forms.Label
$lblGpu.Text = $recText
$lblGpu.ForeColor = $fg
$lblGpu.Location = New-Object System.Drawing.Point(12, 22)
$lblGpu.Size = New-Object System.Drawing.Size(556, 62)
$grpGpu.Controls.Add($lblGpu)

# Game Folder Picker
$lblGame = New-Object System.Windows.Forms.Label
$lblGame.Text = "Game Executable Folder (where the game's .exe lives, e.g. ...\Binaries\Win64):"
$lblGame.Location = New-Object System.Drawing.Point(22, 184)
$lblGame.AutoSize = $true
$form.Controls.Add($lblGame)

$txtGame = New-Object System.Windows.Forms.TextBox
$txtGame.Location = New-Object System.Drawing.Point(22, 208)
$txtGame.Size = New-Object System.Drawing.Size(478, 26)
$txtGame.BackColor = $card
$txtGame.ForeColor = $fg
$form.Controls.Add($txtGame)

$btnBrowse = New-Object System.Windows.Forms.Button
$btnBrowse.Text = "Browse..."
$btnBrowse.Location = New-Object System.Drawing.Point(510, 206)
$btnBrowse.Size = New-Object System.Drawing.Size(92, 28)
$btnBrowse.FlatStyle = 'Flat'
$btnBrowse.BackColor = $card
$btnBrowse.ForeColor = $fg
$btnBrowse.Add_Click({
    $dlg = New-Object System.Windows.Forms.FolderBrowserDialog
    $dlg.Description = "Select the folder containing the game's .exe"
    if ($dlg.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
        $txtGame.Text = $dlg.SelectedPath
    }
})
$form.Controls.Add($btnBrowse)

# Options Panel
$grpOpt = New-Object System.Windows.Forms.GroupBox
$grpOpt.Text = "Install Options"
$grpOpt.ForeColor = $fg
$grpOpt.BackColor = $card
$grpOpt.Location = New-Object System.Drawing.Point(22, 248)
$grpOpt.Size = New-Object System.Drawing.Size(580, 170)
$form.Controls.Add($grpOpt)

$lblProxy = New-Object System.Windows.Forms.Label
$lblProxy.Text = "Proxy DLL:"
$lblProxy.Location = New-Object System.Drawing.Point(14, 30)
$lblProxy.AutoSize = $true
$grpOpt.Controls.Add($lblProxy)

$cmbProxy = New-Object System.Windows.Forms.ComboBox
$cmbProxy.DropDownStyle = 'DropDownList'
$cmbProxy.Items.AddRange(@("dxgi.dll  (Recommended for most DX11/DX12 games)", "winmm.dll  (Fallback if dxgi.dll conflicts)", "version.dll  (Fallback for Unreal / launchers)"))
$cmbProxy.SelectedIndex = 0
$cmbProxy.Location = New-Object System.Drawing.Point(92, 26)
$cmbProxy.Size = New-Object System.Drawing.Size(470, 24)
$cmbProxy.BackColor = $bg
$cmbProxy.ForeColor = $fg
$grpOpt.Controls.Add($cmbProxy)

$chkSpoof = New-Object System.Windows.Forms.CheckBox
$chkSpoof.Text = "Enable DXGI GPU Spoofing (recommended for AMD/Intel if DLSS option is hidden; OFF for NVIDIA)"
$chkSpoof.Checked = ($gpuVendor -ne "nvidia")
$chkSpoof.Location = New-Object System.Drawing.Point(16, 62)
$chkSpoof.Size = New-Object System.Drawing.Size(550, 24)
$grpOpt.Controls.Add($chkSpoof)

$chkFsr4Int8 = New-Object System.Windows.Forms.CheckBox
$chkFsr4Int8.Text = "Enable FSR 4 INT8 mode (allows FSR 4 on NVIDIA RTX & AMD RDNA 3)"
$chkFsr4Int8.Checked = $false
$chkFsr4Int8.Location = New-Object System.Drawing.Point(16, 90)
$chkFsr4Int8.Size = New-Object System.Drawing.Size(550, 24)
$grpOpt.Controls.Add($chkFsr4Int8)

$chkGenericId = New-Object System.Windows.Forms.CheckBox
$chkGenericId.Text = "Use Generic App ID with DLSS (helps SR/RR presets stick in stubborn games)"
$chkGenericId.Checked = $false
$chkGenericId.Location = New-Object System.Drawing.Point(16, 118)
$chkGenericId.Size = New-Object System.Drawing.Size(550, 24)
$grpOpt.Controls.Add($chkGenericId)

$chkNr = New-Object System.Windows.Forms.CheckBox
if ($nrFound) {
    $chkNr.Text = "Copy nvngx_dlssnr.dll from Kestrel Vault ($([Math]::Round($nrFound.Length/1MB,1)) MB) — DLSS 5 stays OFF by default"
    $chkNr.Enabled = $true
} else {
    $chkNr.Text = "Copy nvngx_dlssnr.dll (not found in Kestrel Vault — download in Kestrel Launcher first)"
    $chkNr.Enabled = $false
}
$chkNr.Checked = $false
$chkNr.Location = New-Object System.Drawing.Point(16, 144)
$chkNr.Size = New-Object System.Drawing.Size(550, 22)
$grpOpt.Controls.Add($chkNr)

# Status label
$lblStatus = New-Object System.Windows.Forms.Label
$lblStatus.Text = if ($zipPath) { "Package ready: $($zipPath.Name) ($([Math]::Round($zipPath.Length/1MB,1)) MB)" } elseif (Test-Path -LiteralPath $localDll) { "Extracted package ready next to installer." } else { "Warning: VeloScaler-*.zip or OptiScaler.dll not found next to installer." }
$lblStatus.ForeColor = $muted
$lblStatus.Location = New-Object System.Drawing.Point(22, 430)
$lblStatus.Size = New-Object System.Drawing.Size(580, 32)
$form.Controls.Add($lblStatus)

# Buttons
$btnUninstall = New-Object System.Windows.Forms.Button
$btnUninstall.Text = "Uninstall from Folder"
$btnUninstall.Location = New-Object System.Drawing.Point(22, 470)
$btnUninstall.Size = New-Object System.Drawing.Size(165, 36)
$btnUninstall.FlatStyle = 'Flat'
$btnUninstall.BackColor = [System.Drawing.Color]::FromArgb(70, 32, 32)
$btnUninstall.ForeColor = $fg
$btnUninstall.Add_Click({
    $gd = $txtGame.Text.Trim()
    if (-not $gd -or -not (Test-Path -LiteralPath $gd -PathType Container)) {
        [System.Windows.Forms.MessageBox]::Show("Please select a valid game folder first.", "VeloScaler", 'OK', 'Warning') | Out-Null
        return
    }
    $mfPath = Join-Path $gd '.veloscaler_manifest.json'
    if (-not (Test-Path -LiteralPath $mfPath)) {
        [System.Windows.Forms.MessageBox]::Show("No .veloscaler_manifest.json found in this folder.", "VeloScaler", 'OK', 'Information') | Out-Null
        return
    }
    $mf = Get-Content -LiteralPath $mfPath -Raw | ConvertFrom-Json
    $removed = 0
    foreach ($rel in $mf.files) {
        $fp = Join-Path $gd $rel
        if (Test-Path -LiteralPath $fp -PathType Leaf) {
            Remove-Item -LiteralPath $fp -Force
            $removed++
        }
    }
    Remove-Item -LiteralPath $mfPath -Force
    foreach ($d in @('OptiScaler\D3D12_OptiScaler', 'OptiScaler', 'Licenses')) {
        $dp = Join-Path $gd $d
        if ((Test-Path -LiteralPath $dp) -and ((Get-ChildItem -LiteralPath $dp -Force | Measure-Object).Count -eq 0)) {
            Remove-Item -LiteralPath $dp -Force
        }
    }
    $lblStatus.Text = "Uninstalled $removed VeloScaler files cleanly."
    [System.Windows.Forms.MessageBox]::Show("Removed $removed VeloScaler files cleanly.", "VeloScaler Uninstalled", 'OK', 'Information') | Out-Null
})
$form.Controls.Add($btnUninstall)

$btnInstall = New-Object System.Windows.Forms.Button
$btnInstall.Text = "Install VeloScaler"
$btnInstall.Font = New-Object System.Drawing.Font('Segoe UI', 10, [System.Drawing.FontStyle]::Bold)
$btnInstall.Location = New-Object System.Drawing.Point(412, 470)
$btnInstall.Size = New-Object System.Drawing.Size(190, 36)
$btnInstall.FlatStyle = 'Flat'
$btnInstall.BackColor = $accent
$btnInstall.ForeColor = [System.Drawing.Color]::FromArgb(16, 16, 18)
$btnInstall.Add_Click({
    $gd = $txtGame.Text.Trim()
    if (-not $gd -or -not (Test-Path -LiteralPath $gd -PathType Container)) {
        [System.Windows.Forms.MessageBox]::Show("Please select a valid game folder first.", "VeloScaler", 'OK', 'Warning') | Out-Null
        return
    }
    $exes = @(Get-ChildItem -LiteralPath $gd -Filter '*.exe' -File -ErrorAction SilentlyContinue)
    if ($exes.Count -eq 0) {
        $ans = [System.Windows.Forms.MessageBox]::Show("No .exe files found directly in this folder.`r`nMake sure you picked the binary folder (e.g. ...\Binaries\Win64), not the game root.`r`nContinue anyway?", "No EXE Found", 'YesNo', 'Warning')
        if ($ans -ne [System.Windows.Forms.DialogResult]::Yes) { return }
    }
    $proxyDll = switch ($cmbProxy.SelectedIndex) {
        1 { "winmm.dll" }
        2 { "version.dll" }
        default { "dxgi.dll" }
    }

    $tmp = $null
    $srcRoot = $scriptDir
    try {
        if ($zipPath) {
            $tmp = Join-Path ([System.IO.Path]::GetTempPath()) ("veloscaler_" + [Guid]::NewGuid().ToString('N'))
            New-Item -ItemType Directory -Force -Path $tmp | Out-Null
            Expand-Archive -LiteralPath $zipPath.FullName -DestinationPath $tmp -Force
            $srcRoot = $tmp
        } elseif (-not (Test-Path -LiteralPath $localDll)) {
            [System.Windows.Forms.MessageBox]::Show("Could not find VeloScaler-*.zip or OptiScaler.dll next to the installer.", "Error", 'OK', 'Error') | Out-Null
            return
        }

        $installed = New-Object System.Collections.Generic.List[string]
        Get-ChildItem -LiteralPath $srcRoot -Recurse -File | ForEach-Object {
            $name = $_.Name
            if ($name -match '^VeloScaler-Installer\.(ps1|bat)$' -or $name -match '^VeloScaler-.*\.zip$' -or $name -match '^!!') { return }
            $rel = $_.FullName.Substring($srcRoot.Length).TrimStart('\', '/')
            if ($rel -ieq 'OptiScaler.dll') { $rel = $proxyDll }
            $dst = Join-Path $gd $rel
            $dstDir = Split-Path -Parent $dst
            if (-not (Test-Path -LiteralPath $dstDir)) { New-Item -ItemType Directory -Force -Path $dstDir | Out-Null }
            Copy-Item -LiteralPath $_.FullName -Destination $dst -Force
            $installed.Add($rel) | Out-Null
        }

        # Apply user's guided INI choices cleanly
        $iniPath = Join-Path $gd 'OptiScaler.ini'
        if (Test-Path -LiteralPath $iniPath) {
            $ini = [System.IO.File]::ReadAllText($iniPath)
            if ($chkSpoof.Checked) {
                $ini = [regex]::Replace($ini, '(?m)^Dxgi\s*=.*$', 'Dxgi=true')
            } else {
                $ini = [regex]::Replace($ini, '(?m)^Dxgi\s*=.*$', 'Dxgi=false')
            }
            if ($chkFsr4Int8.Checked) {
                $ini = [regex]::Replace($ini, '(?m)^Fsr4GpuSupport\s*=.*$', 'Fsr4GpuSupport=2')
            }
            if ($chkGenericId.Checked) {
                $ini = [regex]::Replace($ini, '(?m)^UseGenericAppIdWithDlss\s*=.*$', 'UseGenericAppIdWithDlss=true')
            }
            [System.IO.File]::WriteAllText($iniPath, $ini, [System.Text.UTF8Encoding]::new($false))
        }

        if ($chkNr.Checked -and $nrFound) {
            Copy-Item -LiteralPath $nrFound.FullName -Destination (Join-Path $gd 'nvngx_dlssnr.dll') -Force
            $installed.Add('nvngx_dlssnr.dll') | Out-Null
        }

        $manifest = [PSCustomObject]@{
            app = "VeloScaler v0.1.0-alpha"
            proxy_dll = $proxyDll
            gpu_detected = $gpuName
            installed_at = (Get-Date).ToString('o')
            files = $installed
        }
        $manifest | ConvertTo-Json -Depth 4 | Set-Content -LiteralPath (Join-Path $gd '.veloscaler_manifest.json') -Encoding UTF8

        $lblStatus.Text = "Installed $($installed.Count) files via $proxyDll into $gd"
        [System.Windows.Forms.MessageBox]::Show("VeloScaler installed successfully!`r`n`r`nProxy: $proxyDll`r`nFiles: $($installed.Count)`r`nPress Insert in-game to open the overlay.", "VeloScaler Installed", 'OK', 'Information') | Out-Null
    }
    finally {
        if ($tmp -and (Test-Path -LiteralPath $tmp)) {
            Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue
        }
    }
})
$form.Controls.Add($btnInstall)

[void]$form.ShowDialog()
