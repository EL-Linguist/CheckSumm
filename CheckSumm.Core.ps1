#requires -Version 5.1
# CheckSumm.Core.ps1 — Core Engine: Hashing, Releases, Manifests, Context Menu, Backups & Settings (v2.3.0)
# Save in UTF-8 with BOM

$script:AppVersion = "2.3.0"
$script:BaseFolder = $PSScriptRoot
$script:BuildsFile = Join-Path $PSScriptRoot "CheckSumm.builds.json"
$script:SettingsFile = Join-Path $PSScriptRoot "CheckSumm.settings.json"
$script:DefaultSettingsFile = Join-Path $PSScriptRoot "CheckSumm.settings.default.json"
$script:LogFile = Join-Path $PSScriptRoot "CheckSumm.log"
$script:QuietFile = Join-Path $PSScriptRoot "CheckSumm.quiet"

$script:BuiltInBuilds = @(
    [pscustomobject]@{
        Name="Tequila"
        Pattern="Tequila*.zip"
        Checksum=""
        ReleaseUrl="https://github.com/recompdev/tequila/releases"
        AssetFilter="tequila-win64.zip"
        IsLarp=$false
        IsCustom=$false
    }
    [pscustomobject]@{
        Name="VODKA Continued"
        Pattern="VODKA*Continued*.zip"
        Checksum=""
        ReleaseUrl="https://git.gtahub.st/ClemEsBot1/vodka-continued/releases"
        AssetFilter="vodka-continued-win64.zip"
        IsLarp=$false
        IsCustom=$false
    }
    [pscustomobject]@{
        Name="VODKA"
        Pattern="VODKA*.zip"
        Checksum=""
        ReleaseUrl="https://git.gtahub.st/skuza/vodka/releases"
        AssetFilter="vodka-win64.zip"
        IsLarp=$false
        IsCustom=$false
    }
    [pscustomobject]@{
        Name="LarpMoreBetter"
        Pattern="LarpMoreBetter*.zip"
        Checksum=""
        ReleaseUrl="https://github.com/larp-more-better/larp-more-better/releases"
        AssetFilter="larp-more-better*.zip"
        IsLarp=$true
        IsCustom=$false
    }
)

$script:Themes = @{
    Cyan    = @{ Primary = "Cyan";    Border = "DarkCyan";    Accent = "DarkGreen" }
    Green   = @{ Primary = "Green";   Border = "DarkGreen";   Accent = "Cyan" }
    Yellow  = @{ Primary = "Yellow";  Border = "DarkYellow";  Accent = "Cyan" }
    Magenta = @{ Primary = "Magenta"; Border = "DarkMagenta"; Accent = "Cyan" }
}

function Get-ThemeColor {
    param([string]$Role)
    $tName = if ($script:Settings -and $script:Settings.Theme -and $script:Themes.ContainsKey($script:Settings.Theme)) {
        $script:Settings.Theme
    } else {
        "Cyan"
    }
    return [ConsoleColor]$script:Themes[$tName][$Role]
}

function Get-DefaultSettingsHashtable {
    $base = [ordered]@{
        Favorite           = "VODKA Continued"
        Favorites          = @("VODKA Continued")
        FavoriteFolder     = ""
        OnlyFavoriteBuild  = $false
        OnlyFavoriteFolder = $false
        AutoExtract        = $false
        CleanAfterExtract  = $false
        PromptLaunch       = $false
        SoundNotify        = $true
        AutoCloseSuccess   = $false
        LastBuild          = ""
        LastFolder         = ""
        Theme              = "Cyan"
        Language           = "EN"
    }

    if (Test-Path -LiteralPath $script:DefaultSettingsFile -PathType Leaf) {
        try {
            $rawPreset = Get-Content -LiteralPath $script:DefaultSettingsFile -Raw -Encoding UTF8
            if (-not [string]::IsNullOrWhiteSpace($rawPreset)) {
                $presetObj = ConvertFrom-Json -InputObject $rawPreset
                foreach ($p in $presetObj.PSObject.Properties) {
                    if ($base.Contains($p.Name) -and $null -ne $p.Value) {
                        $base[$p.Name] = $p.Value
                    }
                }
            }
        }
        catch {}
    }
    return $base
}

function Save-Settings {
    $favList = @($script:Settings.Favorites | Where-Object { -not [string]::IsNullOrWhiteSpace($_) } | Select-Object -Unique)
    $primaryFav = if ($favList.Count -gt 0) { [string]$favList[0] } else { "" }

    $ordered = [ordered]@{
        Favorite           = $primaryFav
        Favorites          = $favList
        FavoriteFolder     = [string]$script:Settings.FavoriteFolder
        OnlyFavoriteBuild  = [bool]$script:Settings.OnlyFavoriteBuild
        OnlyFavoriteFolder = [bool]$script:Settings.OnlyFavoriteFolder
        AutoExtract        = [bool]$script:Settings.AutoExtract
        CleanAfterExtract  = [bool]$script:Settings.CleanAfterExtract
        PromptLaunch       = [bool]$script:Settings.PromptLaunch
        SoundNotify        = [bool]$script:Settings.SoundNotify
        AutoCloseSuccess   = [bool]$script:Settings.AutoCloseSuccess
        LastBuild          = [string]$script:Settings.LastBuild
        LastFolder         = [string]$script:Settings.LastFolder
        Theme              = [string]$script:Settings.Theme
        Language           = [string]$script:Settings.Language
    }
    $json = ConvertTo-Json -InputObject ([pscustomobject]$ordered) -Depth 5
    $utf8Bom = New-Object System.Text.UTF8Encoding($true)
    [IO.File]::WriteAllText($script:SettingsFile, $json, $utf8Bom)
}

function Save-CustomBuilds {
    param([array]$Builds)
    $data = @(
        foreach ($build in $Builds) {
            [pscustomobject]@{
                Name       = [string]$build.Name
                Pattern    = [string]$build.Pattern
                Checksum   = [string]$build.Checksum
                ReleaseUrl = [string]$build.ReleaseUrl
            }
        }
    )
    $json = if ($data.Count -eq 0) { "[]" } else { ConvertTo-Json -InputObject $data -Depth 4 }
    $utf8Bom = New-Object System.Text.UTF8Encoding($true)
    [IO.File]::WriteAllText($script:BuildsFile, $json, $utf8Bom)
}

function Initialize-AppData {
    $defaults = Get-DefaultSettingsHashtable
    $readOk = $false
    $hasMissingKeys = $false

    if (Test-Path -LiteralPath $script:SettingsFile -PathType Leaf) {
        try {
            $rawJson = Get-Content -LiteralPath $script:SettingsFile -Raw -Encoding UTF8
            if (-not [string]::IsNullOrWhiteSpace($rawJson)) {
                $saved = ConvertFrom-Json -InputObject $rawJson
                $props = @{}
                foreach ($p in $saved.PSObject.Properties) {
                    $props[$p.Name] = $p.Value
                }
                foreach ($key in @($defaults.Keys)) {
                    if ($props.ContainsKey($key) -and $null -ne $props[$key]) {
                        $defaults[$key] = $props[$key]
                    }
                    else {
                        $hasMissingKeys = $true
                    }
                }
                $readOk = $true
            }
        }
        catch {
            $readOk = $false
        }
    }
    else {
        $readOk = $true
        $hasMissingKeys = $true
    }

    if ($defaults.Language -notin @("EN", "RU")) {
        $defaults.Language = "EN"
    }
    if (-not $script:Themes.ContainsKey([string]$defaults.Theme)) {
        $defaults.Theme = "Cyan"
    }

    $favArr = @($defaults.Favorites | Where-Object { -not [string]::IsNullOrWhiteSpace($_) })
    if (-not [string]::IsNullOrWhiteSpace([string]$defaults.Favorite) -and ($defaults.Favorite -notin $favArr)) {
        $favArr = @($defaults.Favorite) + $favArr
        $hasMissingKeys = $true
    }
    $defaults.Favorites = @($favArr | Select-Object -Unique)
    $defaults.Favorite = if ($defaults.Favorites.Count -gt 0) { [string]$defaults.Favorites[0] } else { "" }

    $script:Settings = [pscustomobject]$defaults
    $script:Language = $script:Settings.Language

    if ($readOk -and $hasMissingKeys) {
        Save-Settings
    }

    $script:CustomBuilds = @()
    if (Test-Path -LiteralPath $script:BuildsFile -PathType Leaf) {
        try {
            $raw = Get-Content -LiteralPath $script:BuildsFile -Raw -Encoding UTF8
            if (-not [string]::IsNullOrWhiteSpace($raw) -and $raw.Trim() -ne "[]") {
                $parsed = ConvertFrom-Json -InputObject $raw
                $items = if ($parsed -is [System.Array]) { $parsed } else { @($parsed) }
                $script:CustomBuilds = @(
                    foreach ($item in $items) {
                        if ($item.Name -and $item.Pattern) {
                            $rUrl = if ($item.PSObject.Properties['ReleaseUrl']) { [string]$item.ReleaseUrl } else { "" }
                            [pscustomobject]@{
                                Name        = [string]$item.Name
                                Pattern     = [string]$item.Pattern
                                Checksum    = [string]$item.Checksum
                                ReleaseUrl  = $rUrl
                                AssetFilter = ""
                                IsLarp      = $false
                                IsCustom    = $true
                            }
                        }
                    }
                )
            }
        }
        catch {}
    }

    $script:LogEntries = @()
    if (Test-Path -LiteralPath $script:LogFile -PathType Leaf) {
        foreach ($line in Get-Content -LiteralPath $script:LogFile -Encoding UTF8) {
            if (-not [string]::IsNullOrWhiteSpace($line)) {
                try {
                    $script:LogEntries += ($line | ConvertFrom-Json)
                }
                catch {}
            }
        }
    }

    $script:IsQuiet = (Test-Path -LiteralPath $script:QuietFile -PathType Leaf)
}

function Get-AllBuilds {
    return @($script:BuiltInBuilds) + @($script:CustomBuilds)
}

function Test-Quiet {
    return [bool]$script:IsQuiet
}

function Set-Quiet {
    param([bool]$Enabled)
    $script:IsQuiet = $Enabled
    if ($Enabled) {
        $utf8Bom = New-Object System.Text.UTF8Encoding($true)
        [IO.File]::WriteAllText($script:QuietFile, "1", $utf8Bom)
    }
    elseif (Test-Path -LiteralPath $script:QuietFile) {
        Remove-Item -LiteralPath $script:QuietFile -Force
    }
}

function Write-Log {
    param(
        [string]$Build,
        [string]$Archive,
        [string]$ChecksumFile,
        [string]$Result,
        [string]$Expected="",
        [string]$Actual="",
        [string]$Details=""
    )

    $entry = [pscustomobject]@{
        Date         = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
        Version      = $script:AppVersion
        Build        = $Build
        Archive      = $Archive
        ChecksumFile = $ChecksumFile
        Result       = $Result
        ExpectedHash = $Expected
        ActualHash   = $Actual
        Details      = $Details
    }

    $script:LogEntries += $entry
    Add-Content -LiteralPath $script:LogFile -Value ($entry | ConvertTo-Json -Compress) -Encoding UTF8
}

function Move-FileToRecycleBin {
    param([string]$FilePath)
    Add-Type -AssemblyName Microsoft.VisualBasic
    [Microsoft.VisualBasic.FileIO.FileSystem]::DeleteFile(
        $FilePath,
        [Microsoft.VisualBasic.FileIO.UIOption]::OnlyErrorDialogs,
        [Microsoft.VisualBasic.FileIO.RecycleOption]::SendToRecycleBin
    )
}

function New-DesktopShortcut {
    $desktop = [Environment]::GetFolderPath("Desktop")
    if ([string]::IsNullOrWhiteSpace($desktop) -or -not (Test-Path -LiteralPath $desktop -PathType Container)) {
        $desktop = Join-Path $HOME "Desktop"
    }

    $shortcutPath = Join-Path $desktop "CheckSumm.lnk"
    $batPath = Join-Path $script:BaseFolder "CheckSumm.bat"
    $psExe = "C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe"
    $scriptPath = Join-Path $script:BaseFolder "CheckSumm.ps1"

    $hasNonAscii = ($script:BaseFolder -match '[^\x00-\x7F]')

    $wsh = New-Object -ComObject WScript.Shell
    $shortcut = $wsh.CreateShortcut($shortcutPath)
    if ($hasNonAscii -and (Test-Path -LiteralPath $batPath -PathType Leaf)) {
        $shortcut.TargetPath = $batPath
    }
    else {
        $shortcut.TargetPath = $psExe
        $shortcut.Arguments = "-NoProfile -ExecutionPolicy Bypass -File `"$scriptPath`""
        $shortcut.WorkingDirectory = $script:BaseFolder
    }
    $shortcut.Save()
}

function Install-ZipContextMenu {
    $regBase = "HKCU:\Software\Classes\SystemFileAssociations\.zip\shell\CheckSummVerify"
    $cmdPath = "$regBase\command"
    $psExe = "C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe"
    $scriptPath = Join-Path $script:BaseFolder "CheckSumm.ps1"

    New-Item -Path $cmdPath -Force | Out-Null
    Set-ItemProperty -Path $regBase -Name "(Default)" -Value "CheckSumm: Verify SHA-256" -Force
    Set-ItemProperty -Path $regBase -Name "Icon" -Value "shell32.dll,44" -Force
    Set-ItemProperty -Path $cmdPath -Name "(Default)" -Value "`"$psExe`" -NoProfile -ExecutionPolicy Bypass -File `"$scriptPath`" `"%1`"" -Force
}

function Uninstall-ZipContextMenu {
    $regBase = "HKCU:\Software\Classes\SystemFileAssociations\.zip\shell\CheckSummVerify"
    if (Test-Path -LiteralPath $regBase) {
        Remove-Item -LiteralPath $regBase -Recurse -Force
    }
}

function Test-ZipContextMenu {
    return (Test-Path -LiteralPath "HKCU:\Software\Classes\SystemFileAssociations\.zip\shell\CheckSummVerify")
}

function Play-CompletionSound {
    param([bool]$HasIssues)
    if (-not $script:Settings.SoundNotify) { return }
    try {
        if ($HasIssues) { [System.Media.SystemSounds]::Hand.Play() }
        else { [System.Media.SystemSounds]::Asterisk.Play() }
    }
    catch {}
}

function Detect-BuildByArchiveName {
    param([string]$ArchiveName)
    foreach ($b in @(Get-AllBuilds)) {
        if ($b.Pattern -eq "VODKA*.zip" -and $ArchiveName -match "Continued") { continue }
        if ($ArchiveName -like $b.Pattern) { return $b }
    }
    return $null
}

function Resolve-ChecksumPath {
    param([string]$Folder, [string]$PathCandidate)
    $fullPath = if ([IO.Path]::IsPathRooted($PathCandidate)) { $PathCandidate } else { Join-Path $Folder $PathCandidate }
    if (-not (Test-Path -LiteralPath $fullPath -PathType Leaf)) {
        $similar = @(Get-ChildItem -LiteralPath $Folder -File |
            Where-Object { $_.Name -match 'SHA256|checksum|checksums' } |
            Select-Object -ExpandProperty Name)
        if ($similar.Count -gt 0) {
            throw "$(T 'ChecksumMissing'): $([IO.Path]::GetFileName($fullPath)). $(T 'SimilarFiles'): $($similar -join ', ')"
        }
        throw "$(T 'ChecksumMissing'): $([IO.Path]::GetFileName($fullPath)). $(T 'CheckChecksumLocation')"
    }
    return Get-Item -LiteralPath $fullPath
}

function Find-SingleAutoChecksum {
    param([string]$Folder)
    $standardNames = @("SHA256SUMS.txt", "SHA256SUMS", "checksums.txt")
    $found = @(Get-ChildItem -LiteralPath $Folder -File | Where-Object { $_.Name -in $standardNames })
    if ($found.Count -eq 1) { return $found[0] }
    return $null
}

function Parse-ExpectedHashFromLines {
    param([string[]]$Lines, [string]$ArchiveName)
    foreach ($line in $Lines) {
        if ($line -match '^\s*([0-9A-Fa-f]{64})\s+[* ]?(.+?)\s*$') {
            $hash = $Matches[1]
            $fileName = [IO.Path]::GetFileName($Matches[2].Trim())
            if ([string]::Equals($fileName, $ArchiveName, [StringComparison]::OrdinalIgnoreCase)) {
                return $hash.ToUpperInvariant()
            }
        }
    }
    throw "$(T 'ChecksumEntryMissing'): $ArchiveName"
}

function Get-BuildReleases {
    param($Build)
    if ([string]::IsNullOrWhiteSpace($Build.ReleaseUrl)) { return @() }

    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    $url = [string]$Build.ReleaseUrl
    $releases = @()

    if ($url -match '^https?://github\.com/([^/]+/[^/]+)/releases') {
        $repo = $Matches[1]
        $apiUrl = "https://api.github.com/repos/$repo/releases?per_page=5"
        try {
            $headers = @{ "User-Agent" = "CheckSumm-PowerShell" }
            $apiData = Invoke-RestMethod -Uri $apiUrl -Headers $headers -TimeoutSec 15
            foreach ($rel in @($apiData)) {
                $zipAsset = $null
                $sumAsset = $null
                foreach ($a in @($rel.assets)) {
                    if ($a.name -like "*.zip" -and ($a.name -match "win|x64|64" -or $null -eq $zipAsset)) {
                        if (-not $Build.AssetFilter -or $a.name -like $Build.AssetFilter) {
                            $zipAsset = $a
                        }
                    }
                    if ($a.name -match "SHA256|checksum") {
                        $sumAsset = $a
                    }
                }
                $verTitle = if ($rel.name) { [string]$rel.name } else { [string]$rel.tag_name }
                $releases += [pscustomobject]@{
                    Version     = $verTitle
                    IsBeta      = [bool]$rel.prerelease
                    ZipUrl      = if ($zipAsset) { [string]$zipAsset.browser_download_url } else { "" }
                    ZipName     = if ($zipAsset) { [string]$zipAsset.name } else { "" }
                    ChecksumUrl = if ($sumAsset) { [string]$sumAsset.browser_download_url } else { "" }
                }
            }
            if ($releases.Count -gt 0) { return $releases }
        }
        catch {}
    }

    $resp = Invoke-WebRequest -Uri $url -UseBasicParsing -TimeoutSec 15
    $html = [string]$resp.Content
    $uriObj = [System.Uri]$url
    $baseOrigin = "$($uriObj.Scheme)://$($uriObj.Authority)"

    $links = [regex]::Matches($html, 'href=["'']([^"'']+\.(?:zip|txt))["'']', 'IgnoreCase')
    $allHrefs = @(
        foreach ($lm in $links) {
            $h = $lm.Groups[1].Value
            if ($h -notmatch '^https?://') {
                if ($h.StartsWith("/")) { "$baseOrigin$h" } else { "$($url.TrimEnd('/'))/$h" }
            }
            else { $h }
        }
    )

    $verPattern = '(?:' + [regex]::Escape($Build.Name) + '|v?[0-9]+\.[0-9]+)\s*v?([0-9]+\.[0-9]+(?:\.[0-9]+)?(?:\s*(?:Beta|Hotfix|RC|Alpha)\s*[0-9]*)?)'
    $matches = [regex]::Matches($html, $verPattern, 'IgnoreCase')
    $seen = @{}
    foreach ($m in $matches) {
        $ver = $m.Groups[1].Value.Trim()
        if (-not $seen.ContainsKey($ver)) {
            $seen[$ver] = $true
            $isBeta = ($ver -match "Beta|Alpha|RC|Test|exp")
            $idx = $releases.Count
            $zipCandidate = @($allHrefs | Where-Object { $_ -like "*.zip" -and $_ -notmatch "archive/.*\.zip$" })
            $sumCandidate = @($allHrefs | Where-Object { $_ -match "SHA256SUMS" })

            $zUrl = if ($idx -lt $zipCandidate.Count) { $zipCandidate[$idx] } else { "" }
            $sUrl = if ($idx -lt $sumCandidate.Count) { $sumCandidate[$idx] } else { "" }

            $releases += [pscustomobject]@{
                Version     = $ver
                IsBeta      = $isBeta
                ZipUrl      = $zUrl
                ZipName     = if ($zUrl) { [IO.Path]::GetFileName(($zUrl -split '\?')[0]) } else { "" }
                ChecksumUrl = $sUrl
            }
        }
        if ($releases.Count -ge 5) { break }
    }
    return $releases
}

function New-FolderManifest {
    param([string]$TargetFolder)
    $manifestPath = Join-Path $TargetFolder "CheckSumm.manifest.json"
    $files = @(Get-ChildItem -LiteralPath $TargetFolder -Recurse -File | Where-Object { $_.Name -ne "CheckSumm.manifest.json" })
    $entries = @(
        foreach ($f in $files) {
            $rel = $f.FullName.Substring($TargetFolder.Length).TrimStart('', '/')
            $h = (Get-FileHash -LiteralPath $f.FullName -Algorithm SHA256).Hash.ToUpperInvariant()
            [pscustomobject]@{
                Path   = $rel
                Size   = $f.Length
                Sha256 = $h
            }
        }
    )
    $manifest = [pscustomobject]@{
        Created = (Get-Date -Format "yyyy-MM-dd HH:mm:ss")
        Version = $script:AppVersion
        Count   = $entries.Count
        Files   = $entries
    }
    $json = ConvertTo-Json -InputObject $manifest -Depth 5
    $utf8Bom = New-Object System.Text.UTF8Encoding($true)
    [IO.File]::WriteAllText($manifestPath, $json, $utf8Bom)
    return $manifestPath
}

function Test-FolderManifest {
    param([string]$TargetFolder)
    $manifestPath = Join-Path $TargetFolder "CheckSumm.manifest.json"
    if (-not (Test-Path -LiteralPath $manifestPath -PathType Leaf)) {
        throw "Manifest not found: $manifestPath"
    }
    $raw = Get-Content -LiteralPath $manifestPath -Raw -Encoding UTF8
    $manifest = ConvertFrom-Json -InputObject $raw
    $ok = 0; $modified = 0; $missing = 0
    $issues = @()

    foreach ($entry in @($manifest.Files)) {
        $full = Join-Path $TargetFolder $entry.Path
        if (-not (Test-Path -LiteralPath $full -PathType Leaf)) {
            $missing++
            $issues += "[MISSING] $($entry.Path)"
        }
        else {
            $actual = (Get-FileHash -LiteralPath $full -Algorithm SHA256).Hash.ToUpperInvariant()
            if ($actual -eq $entry.Sha256) {
                $ok++
            }
            else {
                $modified++
                $issues += "[MODIFIED] $($entry.Path)"
            }
        }
    }

    return [pscustomobject]@{
        Ok       = $ok
        Modified = $modified
        Missing  = $missing
        Issues   = $issues
    }
}

function Export-ProfileBackup {
    param([string]$DestFolder)
    $stamp = Get-Date -Format "yyyyMMdd_HHmmss"
    $tempDir = Join-Path $env:TEMP ("CheckSumm_Backup_" + $stamp)
    $zipOut = Join-Path $DestFolder ("CheckSumm_Profile_" + $stamp + ".zip")

    New-Item -Path $tempDir -ItemType Directory -Force | Out-Null
    try {
        foreach ($f in @($script:SettingsFile, $script:BuildsFile, $script:LogFile, $script:QuietFile)) {
            if (Test-Path -LiteralPath $f -PathType Leaf) {
                Copy-Item -LiteralPath $f -Destination $tempDir -Force
            }
        }
        if ((Get-ChildItem -LiteralPath $tempDir -File).Count -eq 0) {
            throw "No profile files to export"
        }
        Compress-Archive -Path (Join-Path $tempDir "*") -DestinationPath $zipOut -Force
    }
    finally {
        if (Test-Path -LiteralPath $tempDir) {
            Remove-Item -LiteralPath $tempDir -Recurse -Force -ErrorAction SilentlyContinue
        }
    }
    return $zipOut
}

function Import-ProfileBackup {
    param([string]$ZipPath)
    $tempDir = Join-Path $env:TEMP ("CheckSumm_Restore_" + [guid]::NewGuid().ToString("N").Substring(0, 8))
    New-Item -Path $tempDir -ItemType Directory -Force | Out-Null
    try {
        Expand-Archive -LiteralPath $ZipPath -DestinationPath $tempDir -Force
        $allowed = @("CheckSumm.settings.json", "CheckSumm.builds.json", "CheckSumm.log", "CheckSumm.quiet")
        $restored = 0
        foreach ($name in $allowed) {
            $src = Join-Path $tempDir $name
            if (Test-Path -LiteralPath $src -PathType Leaf) {
                Copy-Item -LiteralPath $src -Destination (Join-Path $script:BaseFolder $name) -Force
                $restored++
            }
        }
        if ($restored -eq 0) { throw "No valid CheckSumm profile files found in ZIP" }
    }
    finally {
        if (Test-Path -LiteralPath $tempDir) {
            Remove-Item -LiteralPath $tempDir -Recurse -Force -ErrorAction SilentlyContinue
        }
    }
    Initialize-AppData
}
