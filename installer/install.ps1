# MiniMax H3 Studio one-click setup: ComfyUI portable + ComfyUI-GGUF node + 5 MiniMax H3 model files (~32 GB) + H3 Studio.
# Safe to run again: anything already there is skipped, and a broken download continues where it stopped.
$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"
$Studio = Split-Path -Parent $PSScriptRoot           # ...\MiniMax-H3-Studio
$Base   = Split-Path -Parent $Studio                 # the folder that holds MiniMax-H3-Studio (C:\AI recommended)
$Dl     = Join-Path $Base "_downloads"
# use a ComfyUI portable that is already on this PC, otherwise install one next to the Studio folder
$Comfy = Join-Path $Base "ComfyUI_windows_portable"
foreach ($p in @($env:H3_COMFY_DIR, $Comfy, "C:\AI\ComfyUI_windows_portable", (Join-Path $env:USERPROFILE "AI\ComfyUI_windows_portable"))) {
    if ($p -and (Test-Path (Join-Path $p "ComfyUI\main.py"))) { $Comfy = $p; break }
}
$Py = Join-Path $Comfy "python_embeded\python.exe"
function Short($p) { return $p.Replace($env:USERPROFILE, "%USERPROFILE%") }
$Total = 6
function Step($n, $t) { Write-Host ""; Write-Host "[$n/$Total] $t" -ForegroundColor Cyan }
function Ok($t) { Write-Host "   OK  $t" -ForegroundColor Green }
function Size($f) { $b = (Get-Item $f).Length; if ($b -ge 1e9) { return ("{0:N2} GB" -f ($b / 1e9)) } else { return ("{0:N0} MB" -f ($b / 1e6)) } }
function Get-File($url, $out, $bytes) {
    $name = Split-Path -Leaf $out
    if (Test-Path $out) { $len = (Get-Item $out).Length; if (($bytes -and $len -eq $bytes) -or (-not $bytes -and $len -gt 1MB)) { Ok ("{0,-62} {1}" -f $name, (Size $out)); return } }
    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $out) | Out-Null
    $tmp = "$out.part"
    Write-Host "   downloading $name ..."
    & curl.exe -L --fail --retry 30 --retry-delay 5 --retry-all-errors -C - --progress-bar -o $tmp $url
    if ($LASTEXITCODE -ne 0) { throw "Download failed: $name  (run the setup again - it continues where it stopped)" }
    Move-Item -Force $tmp $out
    Ok ("{0,-62} {1}" -f $name, (Size $out))
}
Write-Host "====================================================" -ForegroundColor Yellow
Write-Host "   MiniMax H3 Studio  -  one-click setup" -ForegroundColor Yellow
Write-Host "   video + sound AI: on your laptop (NVIDIA GPU) or on Modal cloud" -ForegroundColor Yellow
Write-Host "====================================================" -ForegroundColor Yellow

Write-Host ""; Write-Host "[1] Checking your PC" -ForegroundColor Cyan
# Laptop mode = MiniMax H3 on this PC's NVIDIA GPU (tested on 8 GB VRAM). Cloud mode = Modal, no GPU needed.
# Cloud-only is never chosen silently when an NVIDIA GPU is here: the reason is shown and you can type L for Laptop mode.
function Run-Smi($fields) {   # one line per NVIDIA GPU, or nothing if nvidia-smi is missing / broken
    $ErrorActionPreference = "Continue"   # (inside this function only) a warning from nvidia-smi must not stop the setup
    $c = Get-Command nvidia-smi -ErrorAction SilentlyContinue
    foreach ($exe in @($(if ($c) { $c.Source }), "$env:SystemRoot\System32\nvidia-smi.exe", "$env:ProgramFiles\NVIDIA Corporation\NVSMI\nvidia-smi.exe")) {
        if (-not $exe -or -not (Test-Path $exe)) { continue }
        try { $o = @(& $exe "--query-gpu=$fields" "--format=csv,noheader,nounits" 2>$null | Where-Object { $_ -match '^[^,]+,\s*[\d.]+' }) } catch { $o = @() }
        if ($o.Count) { return $o }
    }
}
function Ask-Mode($text, $default) {   # returns "L" or "C"; with no default it asks until L or C is typed
    while ($true) {
        $a = "$(Read-Host $text)".Trim().ToUpper()
        if (-not $a -and $default) { return $default }
        if ($a -match '^[LC]') { return $a.Substring(0, 1) }
        Write-Host "   Please type L or C and press Enter." -ForegroundColor Yellow
    }
}
$gpuName = ""; [double]$vram = 0; [int]$driver = 0; [double]$cc = 0; $best = 0; $i = 0
foreach ($line in @(Run-Smi "name,memory.total,driver_version")) {   # more than one NVIDIA GPU: use the biggest
    if (-not $line) { continue }
    $f = $line -split ","; [double]$mb = 0; [void][double]::TryParse($f[1].Trim(), [ref]$mb)
    if (-not $gpuName -or $mb / 1024 -gt $vram) { $gpuName = $f[0].Trim(); $vram = [math]::Round($mb / 1024, 1); $best = $i; [void][int]::TryParse(($f[2].Trim() -split "\.")[0], [ref]$driver) }
    $i++
}
if ($gpuName) { $r = @(Run-Smi "name,compute_cap"); if ($r.Count -gt $best) { [void][double]::TryParse(($r[$best] -split ",")[-1].Trim(), [Globalization.NumberStyles]::Float, [Globalization.CultureInfo]::InvariantCulture, [ref]$cc) } }
$card = ""   # an NVIDIA card Windows can see although nvidia-smi gave nothing = driver problem
if (-not $gpuName) { try { $card = @(Get-CimInstance Win32_VideoController | Where-Object { $_.Name -match "NVIDIA|GeForce|Quadro" } | ForEach-Object { $_.Name })[0] } catch { } }
$ram = 0; try { $ram = [math]::Round((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory / 1GB) } catch { }
# ComfyUI's PyTorch (CUDA 13) runs on RTX 20xx / GTX 16xx and newer; GTX 10xx, 9xx, GT and MX1xx-3xx cannot run it
$old = ($cc -gt 0 -and $cc -lt 7.5) -or ($cc -eq 0 -and $gpuName -match "GTX\s*(7|8|9|10)\d\d|GT\s*\d|\bMX\s*[123]\d\d")
$CloudOnly = $false; $why = ""
$L = "L = Laptop + Cloud (free on your own GPU, about 40 GB download)"; $C = "C = Cloud only (small download)"
Write-Host ""
if ($gpuName) { Ok "GPU: $gpuName, $vram GB VRAM$(if ($ram) { ", $ram GB RAM" })" }

if ($env:H3_CLOUD_ONLY -eq "1") {
    $CloudOnly = $true; $why = "H3_CLOUD_ONLY=1 was set"
} elseif ($card) {
    Write-Host "   Your PC has an NVIDIA card ($card), but its driver is not answering." -ForegroundColor Yellow
    Write-Host "   For Laptop mode: install the newest driver from https://www.nvidia.com/drivers , restart the PC, run this setup again." -ForegroundColor Yellow
    $a = "$(Read-Host '   Press Enter to stop here and update the driver   or   type C = Cloud only for now')".Trim()
    if ($a -notmatch '^[Cc]') { throw "Update the NVIDIA driver, restart the PC and run the setup again." }
    $CloudOnly = $true; $why = "the NVIDIA driver was not answering ($card)"
} elseif (-not $gpuName) {
    $CloudOnly = $true; $why = "no NVIDIA GPU was found on this PC"
    Write-Host "   No NVIDIA GPU found (Intel / AMD graphics cannot run Laptop mode)." -ForegroundColor Yellow
    Write-Host "   Installing CLOUD MODE only (small download). Videos are made on Modal's 48 GB GPU." -ForegroundColor Yellow
} elseif ($old) {
    Write-Host "   This GPU is too old for Laptop mode: it needs RTX 20xx / GTX 16xx or newer." -ForegroundColor Yellow
    if ((Ask-Mode "   Press Enter = Cloud only   or   type L = try Laptop mode anyway (40 GB download, will most likely not start)" "C") -eq "C") { $CloudOnly = $true; $why = "$gpuName is too old for Laptop mode (RTX 20xx / GTX 16xx or newer needed)" }
} elseif ($vram -lt 3.5) {
    $CloudOnly = $true; $why = "$gpuName has only $vram GB VRAM (at least 4 GB needed)"
    Write-Host "   Laptop mode needs at least 4 GB VRAM. Installing CLOUD MODE only (small download)." -ForegroundColor Yellow
} elseif ($vram -lt 5 -or ($ram -gt 0 -and $ram -lt 13)) {   # (a 16 GB laptop can show 14: the built-in graphics keeps some)
    if ($vram -lt 5) { Write-Host "   $vram GB VRAM: Laptop mode is NOT tested on 4 GB. It makes small, slow videos (512x288) and may run out of memory." -ForegroundColor Yellow }
    if ($ram -gt 0 -and $ram -lt 13) { Write-Host "   $ram GB RAM: Laptop mode needs 16 GB RAM. With less it can be extremely slow or stop." -ForegroundColor Yellow }
    Write-Host "   $L" ; Write-Host "   $C"
    if ((Ask-Mode "   Type L or C and press Enter" "") -eq "C") { $CloudOnly = $true; $why = "Cloud only was chosen in the setup" }
} elseif ($vram -lt 7.5) {
    Write-Host "   LAPTOP MODE: yes, with smaller videos: 672x384 on $vram GB VRAM (864x480 needs 8 GB). Tested on 8 GB; on 6 GB it can be slow." -ForegroundColor Yellow
    Write-Host "   $L" ; Write-Host "   $C"
    if ((Ask-Mode "   Press Enter = Laptop + Cloud   or   type C = Cloud only" "L") -eq "C") { $CloudOnly = $true; $why = "Cloud only was chosen in the setup" }
}
if (-not $CloudOnly -and $driver -gt 0 -and $driver -lt 580) {
    Write-Host "   Your NVIDIA driver ($driver) is old. Laptop mode needs driver 580 or newer, or the engine will not start." -ForegroundColor Red
    Write-Host "   Update it from https://www.nvidia.com/drivers (you can do it while the files download), then restart the PC." -ForegroundColor Red
}
if ($CloudOnly) { Write-Host "   ->  CLOUD ONLY, because $why." -ForegroundColor Cyan } else { Write-Host "   ->  LAPTOP + CLOUD" -ForegroundColor Green }
$Flag = Join-Path $Studio "cloud_only.txt"

if ($CloudOnly) {
    $Total = 4
    Step 2 "Python for H3 Studio (small, about 30 MB with the packages)"
    $PyDir = Join-Path $Base "H3_python"; $Py = Join-Path $PyDir "python.exe"
    if (-not (Test-Path $Py)) {
        Get-File "https://www.python.org/ftp/python/3.12.10/python-3.12.10-embed-amd64.zip" (Join-Path $Dl "python-3.12.10-embed-amd64.zip")
        Expand-Archive -Force (Join-Path $Dl "python-3.12.10-embed-amd64.zip") $PyDir
    }
    Get-ChildItem $PyDir -Filter "python3*._pth" | ForEach-Object {   # let the small Python load pip packages
        $t = [IO.File]::ReadAllText($_.FullName); if ($t -match '(?m)^#\s*import site') { [IO.File]::WriteAllText($_.FullName, ($t -replace '(?m)^#\s*import site', 'import site')) } }
    if (-not (Test-Path (Join-Path $PyDir "Lib\site-packages\pip"))) {   # (no "pip --version" probe: its error text would stop this script)
        Get-File "https://bootstrap.pypa.io/get-pip.py" (Join-Path $Dl "get-pip.py")
        & $Py -s (Join-Path $Dl "get-pip.py") --no-warn-script-location -q
        if ($LASTEXITCODE -ne 0) { throw "Could not set up pip. Check the internet and run the setup again." }
    }
    Ok ("Python  ->  " + (Short $PyDir))

    Step 3 "H3 Studio app + Modal tool"
    Write-Host "   installing the app packages (1-3 min) ..."
    & $Py -s -m pip install --disable-pip-version-check --no-warn-script-location -q websocket-client imageio-ffmpeg pillow modal truststore   # -s: ignore packages of another Python on this PC
    if ($LASTEXITCODE -ne 0) { throw "pip could not install the Studio packages. Check the internet and run the setup again." }
    & $Py -s -c "import PIL, imageio_ffmpeg, websocket, modal, truststore"
    if ($LASTEXITCODE -ne 0) { throw "The Studio packages are not complete. Delete the folder $PyDir and run the setup again." }
    Set-Content -Path $Flag -Value $why   # H3 Studio shows this reason when you click Laptop
    Ok "app packages + Modal"

    Step 4 "Desktop shortcut"
    $sh = (New-Object -ComObject WScript.Shell).CreateShortcut((Join-Path ([Environment]::GetFolderPath("Desktop")) "MiniMax H3 Studio.lnk"))
    $sh.TargetPath = Join-Path $Studio "2 - Start H3 Studio.bat"; $sh.WorkingDirectory = $Studio; $sh.IconLocation = "shell32.dll,115"; $sh.Save()
    Ok "Desktop  ->  MiniMax H3 Studio"
    Write-Host ""
    Write-Host "ALL DONE!  Cloud-only setup is finished." -ForegroundColor Green
    Write-Host "H3 Studio opens in your browser now. Press 'Connect Modal', then Generate." -ForegroundColor Green
    Write-Host "Modal gives `$30 free credit every month, but it asks for a card first. Set a budget in Modal (Settings > Usage & Billing)." -ForegroundColor Yellow
    if ($gpuName -or $card) { Write-Host "Want Laptop mode later? Run this setup again and type L." -ForegroundColor Yellow }
    exit 0
}
if (Test-Path $Flag) { Remove-Item -Force $Flag }   # full setup on an NVIDIA PC: Laptop mode on again
$freeGB = [math]::Round((Get-Item $Base).PSDrive.Free / 1GB)
if ($freeGB -lt 45) { Write-Host "   WARNING: only $freeGB GB free on this drive (about 40 GB is needed)" -ForegroundColor Red } else { Ok "$freeGB GB free disk" }

Step 2 "ComfyUI portable"
if (Test-Path (Join-Path $Comfy "ComfyUI\main.py")) { Ok ("ComfyUI is ready  ->  " + (Short $Comfy)) } else {
    Get-File "https://www.7-zip.org/a/7zr.exe" (Join-Path $Dl "7zr.exe")
    Get-File "https://github.com/Comfy-Org/ComfyUI/releases/download/v0.43.0/ComfyUI_windows_portable_nvidia.7z" (Join-Path $Dl "ComfyUI_windows_portable_nvidia.7z")
    Write-Host "   extracting (2-5 min) ..."
    & (Join-Path $Dl "7zr.exe") x (Join-Path $Dl "ComfyUI_windows_portable_nvidia.7z") "-o$Base" -y | Out-Null
    if (-not (Test-Path (Join-Path $Comfy "ComfyUI\main.py"))) { throw "Extract failed. Delete $Dl\ComfyUI_windows_portable_nvidia.7z and run the setup again." }
    Ok ("ComfyUI  ->  " + (Short $Comfy))
}

Step 3 "ComfyUI-GGUF node (runs the small 8 GB model)"
$gg = Join-Path $Comfy "ComfyUI\custom_nodes\ComfyUI-GGUF"
if (-not (Test-Path (Join-Path $gg "__init__.py"))) {
    Get-File "https://github.com/city96/ComfyUI-GGUF/archive/refs/heads/main.zip" (Join-Path $Dl "ComfyUI-GGUF-main.zip")
    Expand-Archive -Force (Join-Path $Dl "ComfyUI-GGUF-main.zip") (Join-Path $Dl "gguf")
    Move-Item -Force (Join-Path $Dl "gguf\ComfyUI-GGUF-main") $gg
}
$lp = Join-Path $gg "loader.py"; $src = [IO.File]::ReadAllText($lp)
if ($src -notmatch '"minimax_h3"') { [IO.File]::WriteAllText($lp, $src.Replace('IMG_ARCH_LIST = {', 'IMG_ARCH_LIST = {"minimax_h3", ')) }   # lets the node load MiniMax H3 GGUF files
& $Py -s -m pip install --disable-pip-version-check --no-warn-script-location -q -r (Join-Path $gg "requirements.txt")
if ($LASTEXITCODE -ne 0) { throw "pip could not install the GGUF package. Check the internet and run the setup again." }
Ok "ComfyUI-GGUF node + MiniMax H3 support"

Step 4 "5 model files (~32 GB)  -  the long part, you can leave it running"
$M  = Join-Path $Comfy "ComfyUI\models"
$HF = "https://huggingface.co"
Get-File "$HF/Comfy-Org/MiniMax-H3/resolve/main/text_encoders/qwen3vl_32b_minimax_h3_nvfp4_awq.safetensors" "$M\text_encoders\qwen3vl_32b_minimax_h3_nvfp4_awq.safetensors" 15687142551
Get-File "$HF/Comfy-Org/MiniMax-H3/resolve/main/vae/minimax_h3_video_vae_int8_convrot.safetensors" "$M\vae\minimax_h3_video_vae_int8_convrot.safetensors" 2811065184
Get-File "$HF/Comfy-Org/MiniMax-H3/resolve/main/vae/minimax_h3_audio_vae_fp32.safetensors" "$M\vae\minimax_h3_audio_vae_fp32.safetensors" 605254808
Get-File "$HF/molbal/MiniMax-H3-GGUF/resolve/main/minimax_h3_fl2va_pruned_fp8_Q4_0.gguf" "$M\unet\minimax_h3_fl2va_pruned_fp8_Q4_0.gguf" 11377542880
Get-File "$HF/lightx2v/Minimax-h3-Turbo/resolve/main/minimax_h3_fl2v_turbo_8step_v1.0_comfyui_bf16.safetensors" "$M\loras\minimax_h3_fl2v_turbo_8step_v1.0_comfyui_bf16.safetensors" 1956193000

Step 5 "H3 Studio app"
Write-Host "   installing the app packages (1-2 min, longer on a slow connection) ..."
& $Py -s -m pip install --disable-pip-version-check --no-warn-script-location -q websocket-client imageio-ffmpeg pillow
if ($LASTEXITCODE -ne 0) { throw "pip could not install the Studio packages. Check the internet and run the setup again." }
Copy-Item -Force (Join-Path $Studio "workflow\MiniMax_H3_8GB.json") (Join-Path $Comfy "MiniMax_H3_8GB.json")
Ok "app packages + ComfyUI workflow (MiniMax_H3_8GB.json)"

Step 6 "Desktop shortcut"
$sh = (New-Object -ComObject WScript.Shell).CreateShortcut((Join-Path ([Environment]::GetFolderPath("Desktop")) "MiniMax H3 Studio.lnk"))
$sh.TargetPath = Join-Path $Studio "2 - Start H3 Studio.bat"; $sh.WorkingDirectory = $Studio; $sh.IconLocation = "shell32.dll,115"; $sh.Save()
Ok "Desktop  ->  MiniMax H3 Studio"
Write-Host ""
Write-Host "ALL DONE!  Laptop setup is finished." -ForegroundColor Green
Write-Host "H3 Studio opens in your browser now. Next time: double-click 'MiniMax H3 Studio' on the desktop." -ForegroundColor Green
