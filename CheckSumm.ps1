#requires -Version 5.1
param(
    [Parameter(ValueFromRemainingArguments = $true)]
    [string[]]$DroppedPaths
)

$ErrorActionPreference = "Stop"

# CheckSumm — SHA-256 Archive & Release Verifier (v2.3.0)
# Save in UTF-8 with BOM

. "$PSScriptRoot\CheckSumm.Core.ps1"
. "$PSScriptRoot\CheckSumm.Locale.ps1"

Initialize-AppData

function Select-Build {
    $builds = @(Get-AllBuilds)
    $favs = @($script:Settings.Favorites)

    if ($script:Settings.OnlyFavoriteBuild -and $favs.Count -gt 0) {
        $builds = @($builds | Where-Object { $_.Name -in $favs })
    }

    if ($builds.Count -eq 0) {
        throw (T "NoAvailableBuilds")
    }

    if ($builds.Count -eq 1 -and $script:Settings.OnlyFavoriteBuild) {
        return $builds[0]
    }

    Write-Section (T "BuildSelection")
    $labels = @(
        foreach ($build in $builds) {
            $suffix = @()
            if ($build.Name -in $favs) { $suffix += "★ $(T 'FavoriteLabel')" }
            if ($build.IsCustom) { $suffix += "• $(T 'CustomLabel')" }
            if ($build.Checksum) { $suffix += "[$($build.Checksum)]" }

            if ($suffix.Count -gt 0) {
                "$($build.Name)  $($suffix -join ' ')"
            }
            else {
                $build.Name
            }
        }
    )

    Show-MenuItems -Items $labels -Accent
    return $builds[(Read-Choice (T "Choice") 1 $builds.Count) - 1]
}

function Prompt-FolderChoice {
    param([string]$SectionTitle)
    Write-Section $SectionTitle

    $desktop = [Environment]::GetFolderPath("Desktop")
    $defaultFolder = Join-Path $desktop "CHECKSUMM"
    $desktopLabel = if (Test-Path -LiteralPath $defaultFolder -PathType Container) { T "DefaultFolder" } else { T "Desktop" }

    $items = @($desktopLabel, (T "Downloads"), (T "Documents"), (T "ManualPath"))
    Show-MenuItems -Items $items -Accent
    $choice = Read-Choice (T "Choice") 1 $items.Count

    switch ($choice) {
        1 { $path = if (Test-Path -LiteralPath $defaultFolder -PathType Container) { $defaultFolder } else { $desktop } }
        2 { $path = Join-Path $HOME "Downloads" }
        3 { $path = [Environment]::GetFolderPath("MyDocuments") }
        4 { $path = (Read-Host "  $(T 'EnterFolderPath')").Trim('"') }
    }

    if ([string]::IsNullOrWhiteSpace($path) -or -not (Test-Path -LiteralPath $path -PathType Container)) {
        throw "$(T 'FolderNotFound'): $path"
    }

    return (Resolve-Path -LiteralPath $path).Path
}

function Select-Folder {
    if ($script:Settings.OnlyFavoriteFolder -and $script:Settings.FavoriteFolder) {
        if (Test-Path -LiteralPath $script:Settings.FavoriteFolder -PathType Container) {
            return (Resolve-Path -LiteralPath $script:Settings.FavoriteFolder).Path
        }
        throw "$(T 'FolderNotFound'): $($script:Settings.FavoriteFolder)"
    }
    return Prompt-FolderChoice -SectionTitle (T "FolderSelection")
}

function Select-Archives {
    param([string]$Folder, [string]$Pattern)

    if ($Pattern -eq "VODKA*.zip") {
        $archives = @(
            Get-ChildItem -LiteralPath $Folder -File -Filter $Pattern |
                Where-Object { $_.Name -notmatch "Continued" } |
                Sort-Object Name
        )
    }
    else {
        $archives = @(
            Get-ChildItem -LiteralPath $Folder -File -Filter $Pattern |
                Sort-Object Name
        )
    }

    if ($archives.Count -eq 0) {
        throw "$(T 'NoArchives'): $Pattern"
    }

    Write-Section (T "ArchiveSelection")
    Write-Line ("  " + (T "EnterArchiveSelection")) Gray
    $labels = @($archives | ForEach-Object {
        $mb = [Math]::Round($_.Length / 1MB, 1)
        "$($_.Name)  ($mb MB)"
    })
    Show-MenuItems -Items $labels -Accent

    while ($true) {
        Write-Host ""
        Write-Host "  $(T 'PromptInput') $(T 'ArchiveNumbersPrompt'): " -NoNewline -ForegroundColor (Get-ThemeColor "Primary")
        $selection = (Read-Host).Trim()

        if ($selection -match '^(all|все|всё)$') {
            return $archives
        }

        $indexes = @()
        $valid = $true
        foreach ($part in ($selection -split '[,; ]+' | Where-Object { $_ })) {
            $number = 0
            if (-not [int]::TryParse($part, [ref]$number) -or $number -lt 1 -or $number -gt $archives.Count) {
                $valid = $false
                break
            }
            $indexes += $number
        }

        if ($valid -and $indexes.Count -gt 0) {
            $unique = @($indexes | Select-Object -Unique)
            return @($unique | ForEach-Object { $archives[$_ - 1] })
        }
        Write-Line ("  " + (T "InvalidArchiveSelection")) Yellow
    }
}

function Select-ChecksumSource {
    param([string]$Folder, $Build, [System.IO.FileInfo]$PreselectedFile = $null)

    if ($Build -and $Build.IsLarp) {
        return [pscustomobject]@{ Mode = "Larp"; File = $null; Hash = ""; RemoteLines = @(); SourceLabel = "LarpPerArchive" }
    }

    if ($null -ne $PreselectedFile) {
        Write-Line "  [i] $(T 'DroppedChecksumUsed'): $($PreselectedFile.Name)" (Get-ThemeColor "Primary")
        return [pscustomobject]@{ Mode = "File"; File = $PreselectedFile; Hash = ""; RemoteLines = @(); SourceLabel = $PreselectedFile.Name }
    }

    if ($Build -and $Build.Checksum) {
        $f = Resolve-ChecksumPath -Folder $Folder -PathCandidate ([string]$Build.Checksum)
        return [pscustomobject]@{ Mode = "File"; File = $f; Hash = ""; RemoteLines = @(); SourceLabel = $f.Name }
    }

    $autoFile = Find-SingleAutoChecksum -Folder $Folder
    if ($null -ne $autoFile) {
        Write-Line "  [i] $(T 'AutoChecksumUsed'): $($autoFile.Name)" (Get-ThemeColor "Primary")
        return [pscustomobject]@{ Mode = "File"; File = $autoFile; Hash = ""; RemoteLines = @(); SourceLabel = $autoFile.Name }
    }

    $presets = @(
        "SHA256SUMS.txt",
        "SHA256SUMS",
        "checksums.txt",
        (T "EnterChecksumName"),
        (T "PasteClipboardHash"),
        (T "EnterRemoteUrl")
    )
    Write-Section (T "ChecksumSelection")
    Show-MenuItems -Items $presets -Accent
    $choice = Read-Choice (T "Choice") 1 $presets.Count

    if ($choice -eq 4) {
        $name = (Read-Host "  $(T 'ChecksumNamePrompt')").Trim('"').Trim()
        if ([string]::IsNullOrWhiteSpace($name)) { throw (T "ChecksumFileNotSpecified") }
        $f = Resolve-ChecksumPath -Folder $Folder -PathCandidate $name
        return [pscustomobject]@{ Mode = "File"; File = $f; Hash = ""; RemoteLines = @(); SourceLabel = $f.Name }
    }
    elseif ($choice -eq 5) {
        $rawInput = (Read-Host "  $(T 'ClipboardHashPrompt')").Trim()
        if ([string]::IsNullOrWhiteSpace($rawInput)) {
            $rawInput = (Get-Clipboard -Raw).Trim()
        }
        if ($rawInput -notmatch '^[0-9A-Fa-f]{64}$') {
            throw (T "InvalidHashFormat")
        }
        return [pscustomobject]@{ Mode = "DirectHash"; File = $null; Hash = $rawInput.ToUpperInvariant(); RemoteLines = @(); SourceLabel = "Clipboard" }
    }
    elseif ($choice -eq 6) {
        $url = (Read-Host "  $(T 'RemoteUrlPrompt')").Trim()
        if ([string]::IsNullOrWhiteSpace($url)) { throw (T "ChecksumFileNotSpecified") }
        Write-Line "  $(T 'FetchingRemote')" (Get-ThemeColor "Primary")
        [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
        $resp = Invoke-WebRequest -Uri $url -UseBasicParsing -TimeoutSec 15
        $lines = @($resp.Content -split "`r?`n")
        return [pscustomobject]@{ Mode = "RemoteLines"; File = $null; Hash = ""; RemoteLines = $lines; SourceLabel = $url }
    }

    $f = Resolve-ChecksumPath -Folder $Folder -PathCandidate $presets[$choice - 1]
    return [pscustomobject]@{ Mode = "File"; File = $f; Hash = ""; RemoteLines = @(); SourceLabel = $f.Name }
}

function Invoke-ArchiveAuditAndExtract {
    param([System.IO.FileInfo]$Archive)
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    Write-Line "  $(T 'AuditScanning')" DarkGray

    $zip = [System.IO.Compression.ZipFile]::OpenRead($Archive.FullName)
    $dangerous = @()
    $executables = @()
    $topFolders = @{}

    try {
        foreach ($entry in $zip.Entries) {
            $norm = $entry.FullName.Replace('', '/')
            $parts = $norm -split '/'
            if ($parts.Count -gt 1 -and -not [string]::IsNullOrWhiteSpace($parts[0])) {
                $topFolders[$parts[0]] = $true
            }
            if (-not $norm.EndsWith('/')) {
                $ext = [IO.Path]::GetExtension($norm).ToLowerInvariant()
                if ($ext -in @('.vbs', '.ps1', '.bat', '.cmd', '.scr', '.js', '.wsf', '.hta')) {
                    $dangerous += $norm
                }
                elseif ($ext -eq '.exe') {
                    $executables += $norm
                }
            }
        }
    }
    finally {
        $zip.Dispose()
    }

    if ($dangerous.Count -gt 0) {
        Write-Line "  ⚠ $(T 'AuditDanger'): $($dangerous -join ', ')" Red
    }
    if ($executables.Count -gt 0) {
        Write-Line "  [i] $(T 'AuditExeFound'): $(($executables | Select-Object -First 3) -join ', ')" Cyan
    }

    $baseOut = Join-Path $Archive.DirectoryName ([IO.Path]::GetFileNameWithoutExtension($Archive.Name))
    $tempExtract = Join-Path $Archive.DirectoryName ("_tmp_" + [guid]::NewGuid().ToString("N").Substring(0, 8))

    Write-Line "  $(T 'Extracting')" (Get-ThemeColor "Primary")
    Expand-Archive -LiteralPath $Archive.FullName -DestinationPath $tempExtract -Force

    if (-not (Test-Path -LiteralPath $baseOut -PathType Container)) {
        New-Item -Path $baseOut -ItemType Directory -Force | Out-Null
    }

    $topItems = @(Get-ChildItem -LiteralPath $tempExtract)
    if ($topItems.Count -eq 1 -and $topItems[0].PSIsContainer) {
        Get-ChildItem -LiteralPath $topItems[0].FullName | Move-Item -Destination $baseOut -Force
    }
    else {
        Get-ChildItem -LiteralPath $tempExtract | Move-Item -Destination $baseOut -Force
    }
    Remove-Item -LiteralPath $tempExtract -Recurse -Force -ErrorAction SilentlyContinue
    Write-Line "  ✓ $(T 'ExtractedTo'): $baseOut" Green

    if ($script:Settings.CleanAfterExtract) {
        Move-FileToRecycleBin -FilePath $Archive.FullName
        Write-Line "  ♻ $(T 'MovedToRecycle')" Gray
    }

    if ($script:Settings.PromptLaunch) {
        $exes = @(Get-ChildItem -LiteralPath $baseOut -Recurse -File -Filter "*.exe")
        if ($exes.Count -gt 0) {
            $launcher = $exes | Where-Object { $_.Name -match "launcher" } | Select-Object -First 1
            if ($null -eq $launcher) { $launcher = $exes[0] }
            Write-Host "  $(T 'LaunchPrompt') [$($launcher.Name)]: " -NoNewline -ForegroundColor Yellow
            $ans = (Read-Host).Trim()
            if ($ans -match '^(y|yes|д|да)$') {
                Write-Line "  $(T 'Launching') $($launcher.Name)..." Green
                Start-Process -FilePath $launcher.FullName -WorkingDirectory $launcher.DirectoryName
            }
        }
    }
}

function Run-VerificationBatch {
    param(
        [System.IO.FileInfo[]]$Archives,
        $Build,
        [string]$Folder,
        [System.IO.FileInfo]$PreselectedChecksum = $null
    )

    $buildLabel = if ($Build) { $Build.Name } else { "QuickCheck" }
    $source = Select-ChecksumSource -Folder $Folder -Build $Build -PreselectedFile $PreselectedChecksum

    $passed = 0
    $mismatch = 0
    $errors = 0

    Write-Section (T "Results")

    foreach ($archive in $Archives) {
        $checksumLabel = $source.SourceLabel
        try {
            if (-not (Test-Quiet)) {
                Write-Line "  $(T 'Verifying'): $($archive.Name)" (Get-ThemeColor "Primary")
            }

            if ($source.Mode -eq "Larp") {
                $cName = [IO.Path]::GetFileNameWithoutExtension($archive.Name) + ".SHA256SUMS.txt"
                $cPath = Join-Path $Folder $cName
                if (-not (Test-Path -LiteralPath $cPath -PathType Leaf)) {
                    throw "$(T 'LarpChecksumMissing'): $cName"
                }
                $checksumLabel = $cName
                $expected = Parse-ExpectedHashFromLines -Lines (Get-Content -LiteralPath $cPath) -ArchiveName $archive.Name
            }
            elseif ($source.Mode -eq "File") {
                $expected = Parse-ExpectedHashFromLines -Lines (Get-Content -LiteralPath $source.File.FullName) -ArchiveName $archive.Name
            }
            elseif ($source.Mode -eq "RemoteLines") {
                $expected = Parse-ExpectedHashFromLines -Lines $source.RemoteLines -ArchiveName $archive.Name
            }
            else {
                $expected = $source.Hash
            }

            $actual = (Get-FileHash -LiteralPath $archive.FullName -Algorithm SHA256).Hash.ToUpperInvariant()

            if ($actual -eq $expected) {
                $passed++
                if (-not (Test-Quiet)) {
                    Write-Line "  ✓ $(T 'HashMatches')" Green
                    $fun = Get-Random -InputObject (T "FunMessages")
                    Write-Line "    $fun" DarkGreen
                }
                Write-Log -Build $buildLabel -Archive $archive.Name -ChecksumFile $checksumLabel -Result "OK" -Expected $expected -Actual $actual

                if ($script:Settings.AutoExtract) {
                    Invoke-ArchiveAuditAndExtract -Archive $archive
                }
            }
            else {
                $mismatch++
                Write-Line "  ⚠ $(T 'WarningMismatch'): $($archive.Name)" Red
                Write-Line "    $(T 'ExpectedHash'): $expected" Yellow
                Write-Line "    $(T 'ActualHash'):   $actual" Yellow
                Write-Log -Build $buildLabel -Archive $archive.Name -ChecksumFile $checksumLabel -Result "MISMATCH" -Expected $expected -Actual $actual -Details "Hashes differ"
            }
        }
        catch {
            $errors++
            Write-Line "  ✗ $(T 'Error') [$($archive.Name)]: $($_.Exception.Message)" Red
            Write-Log -Build $buildLabel -Archive $archive.Name -ChecksumFile $checksumLabel -Result "ERROR" -Details $_.Exception.Message
        }
    }

    $hasIssues = ($mismatch -gt 0 -or $errors -gt 0)
    Play-CompletionSound -HasIssues $hasIssues

    Write-Host ""
    Write-Separator
    Write-Line ("  {0}: {1}   {2}: {3}   {4}: {5}" -f
        (T "Passed"), $passed, (T "Mismatches"), $mismatch, (T "Errors"), $errors) (Get-ThemeColor "Primary")
    Write-Line "  $(T 'LogSaved'): $script:LogFile" Gray

    return [pscustomobject]@{ Passed = $passed; Mismatch = $mismatch; Errors = $errors; HasIssues = $hasIssues }
}

function Invoke-Checks {
    $build = Select-Build
    $folder = Select-Folder
    $archives = @(Select-Archives -Folder $folder -Pattern $build.Pattern)

    $script:Settings.LastBuild = $build.Name
    $script:Settings.LastFolder = $folder
    Save-Settings

    return Run-VerificationBatch -Archives $archives -Build $build -Folder $folder
}

function Invoke-RepeatLastCheck {
    $build = @(Get-AllBuilds | Where-Object { $_.Name -eq $script:Settings.LastBuild } | Select-Object -First 1)
    if ($build.Count -eq 0) { throw (T "NoAvailableBuilds") }
    if (-not (Test-Path -LiteralPath $script:Settings.LastFolder -PathType Container)) {
        throw "$(T 'FolderNotFound'): $($script:Settings.LastFolder)"
    }
    $archives = @(Select-Archives -Folder $script:Settings.LastFolder -Pattern $build[0].Pattern)
    return Run-VerificationBatch -Archives $archives -Build $build[0] -Folder $script:Settings.LastFolder
}

function Invoke-FavoriteUpdates {
    Show-Header
    Write-Section (T "ReleasesTitle")

    $all = @(Get-AllBuilds)
    $favNames = @($script:Settings.Favorites)
    $favBuilds = @($all | Where-Object { $_.Name -in $favNames -and -not [string]::IsNullOrWhiteSpace($_.ReleaseUrl) })

    if ($favBuilds.Count -eq 0) {
        Write-Line "  $(T 'NoFavoriteReleases')" Yellow
        Read-Host "  $(T 'PressEnter')"
        return
    }

    $resultsByBuild = @()
    foreach ($b in $favBuilds) {
        Write-Line "  $(T 'FetchingReleases') $($b.Name)..." (Get-ThemeColor "Primary")
        try {
            $rels = @(Get-BuildReleases -Build $b)
            $resultsByBuild += [pscustomobject]@{ Build = $b; Releases = $rels; Error = "" }
            if ($rels.Count -gt 0) {
                $latest = $rels[0]
                $tag = if ($latest.IsBeta) { "[$(T 'BetaTag')]" } else { "[$(T 'StableTag')]" }
                $col = if ($latest.IsBeta) { "Yellow" } else { "Green" }
                Write-Line "    ✓ $($b.Name): $($latest.Version) $tag" $col
            }
            else {
                Write-Line "    • $($b.Name): no releases parsed ($($b.ReleaseUrl))" DarkGray
            }
        }
        catch {
            $resultsByBuild += [pscustomobject]@{ Build = $b; Releases = @(); Error = $_.Exception.Message }
            Write-Line "    ✗ $($b.Name): $(T 'FetchFailed') ($($_.Exception.Message))" Red
        }
    }

    Write-Host ""
    Write-Separator
    Write-Line "  $(T 'SelectBuildForReleases'):" White
    $menuLabels = @($resultsByBuild | ForEach-Object {
        $topVer = if ($_.Releases.Count -gt 0) { $_.Releases[0].Version } else { "open URL" }
        "$($_.Build.Name)  [$topVer]"
    }) + @((T "Back"))

    Show-MenuItems -Items $menuLabels -Accent
    $bChoice = Read-Choice (T "Choice") 1 $menuLabels.Count
    if ($bChoice -eq $menuLabels.Count) { return }

    $selectedEntry = $resultsByBuild[$bChoice - 1]
    $selBuild = $selectedEntry.Build
    $relsList = @($selectedEntry.Releases)

    if ($relsList.Count -eq 0) {
        Start-Process $selBuild.ReleaseUrl
        return
    }

    Write-Section "$($selBuild.Name) — RELEASES"
    for ($i = 0; $i -lt $relsList.Count; $i++) {
        $r = $relsList[$i]
        $tag = if ($r.IsBeta) { "[$(T 'BetaTag')]" } else { "[$(T 'StableTag')]" }
        $col = if ($r.IsBeta) { "Yellow" } else { "Green" }
        Write-Host ("  [{0}] " -f ($i + 1)) -NoNewline -ForegroundColor (Get-ThemeColor "Primary")
        Write-Host "$($r.Version)  " -NoNewline -ForegroundColor White
        Write-Host $tag -ForegroundColor $col
    }

    Write-Host ""
    Write-Host "  $(T 'PromptInput') $(T 'SelectReleaseToDownload') [0-$($relsList.Count)]: " -NoNewline -ForegroundColor (Get-ThemeColor "Primary")
    $rNum = 0
    $rawSel = Read-Host
    if (-not [int]::TryParse($rawSel, [ref]$rNum) -or $rNum -lt 1 -or $rNum -gt $relsList.Count) {
        return
    }

    $chosenRel = $relsList[$rNum - 1]
    if ([string]::IsNullOrWhiteSpace($chosenRel.ZipUrl)) {
        Write-Line "  $(T 'NoDirectZip')" Yellow
        Start-Process $selBuild.ReleaseUrl
        Start-Sleep -Seconds 1
        return
    }

    $targetDir = Select-Folder
    $zipName = if ($chosenRel.ZipName) { $chosenRel.ZipName } else { "$($selBuild.Name)-release.zip" }
    $zipDest = Join-Path $targetDir $zipName

    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    Write-Line "  $(T 'Downloading') $zipName..." (Get-ThemeColor "Primary")
    Invoke-WebRequest -Uri $chosenRel.ZipUrl -OutFile $zipDest -UseBasicParsing

    $sumFileObj = $null
    if (-not [string]::IsNullOrWhiteSpace($chosenRel.ChecksumUrl)) {
        $sumName = [IO.Path]::GetFileName(($chosenRel.ChecksumUrl -split '\?')[0])
        if ([string]::IsNullOrWhiteSpace($sumName)) { $sumName = "SHA256SUMS.txt" }
        $sumDest = Join-Path $targetDir $sumName
        Write-Line "  $(T 'Downloading') $sumName..." DarkGray
        Invoke-WebRequest -Uri $chosenRel.ChecksumUrl -OutFile $sumDest -UseBasicParsing
        $sumFileObj = Get-Item -LiteralPath $sumDest
    }

    Write-Line "  $(T 'DownloadComplete')" Green
    $zipItem = Get-Item -LiteralPath $zipDest
    $null = Run-VerificationBatch -Archives @($zipItem) -Build $selBuild -Folder $targetDir -PreselectedChecksum $sumFileObj
    Read-Host "  $(T 'PressEnter')"
}

function Invoke-FolderManifestMenu {
    Show-Header
    Write-Section (T "ManifestTitle")
    $items = @(
        (T "CreateManifest"),
        (T "VerifyManifest"),
        (T "Back")
    )
    Show-MenuItems -Items $items -Accent
    $choice = Read-Choice (T "Choice") 1 3
    if ($choice -eq 3) { return }

    try {
        $folder = Prompt-FolderChoice -SectionTitle (T "FolderSelection")
        if ($choice -eq 1) {
            $mPath = New-FolderManifest -TargetFolder $folder
            Write-Line "  ✓ $(T 'ManifestCreated'): $mPath" Green
        }
        else {
            $res = Test-FolderManifest -TargetFolder $folder
            $col = if ($res.Modified -gt 0 -or $res.Missing -gt 0) { "Red" } else { "Green" }
            Write-Line ("  " + ((T "ManifestSummary") -f $res.Ok, $res.Modified, $res.Missing)) $col
            foreach ($iss in $res.Issues) {
                Write-Line "    • $iss" Yellow
            }
        }
    }
    catch {
        Write-Line "  ✗ $(T 'Error'): $($_.Exception.Message)" Red
    }
    Read-Host "  $(T 'PressEnter')"
}

function Invoke-GenerateChecksums {
    Show-Header
    $folder = Select-Folder
    $archives = @(Select-Archives -Folder $folder -Pattern "*.zip")

    $outPath = Join-Path $folder "SHA256SUMS.txt"
    $lines = @()
    Write-Section (T "GenerateChecksums")

    foreach ($arch in $archives) {
        $h = (Get-FileHash -LiteralPath $arch.FullName -Algorithm SHA256).Hash.ToLowerInvariant()
        $lines += "$h *$($arch.Name)"
        Write-Line "  ✓ $($arch.Name) -> $h" Green
    }

    $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
    [IO.File]::WriteAllLines($outPath, $lines, $utf8NoBom)
    Write-Host ""
    Write-Line "  $(T 'GenSumsCreated'): $outPath" (Get-ThemeColor "Primary")
    Read-Host "  $(T 'PressEnter')"
}

function Manage-Builds {
    while ($true) {
        Show-Header
        Write-Section (T "BuildsTitle")

        $favList = @($script:Settings.Favorites)
        $favDisplay = if ($favList.Count -gt 0) { $favList -join ", " } else { T "NotSet" }
        Write-Line ("  ★ $(T 'FavoriteBuildsLabel'): $favDisplay") (Get-ThemeColor "Primary")
        Write-Line ("    " + (T "BuiltInCannotDelete")) DarkGray
        Write-Line ("    " + (T "CustomSavedBesideScript")) DarkGray
        Write-Host ""

        $items = @(
            (T "AddBuild"),
            (T "DeleteBuild"),
            (T "ToggleFavoriteBuild"),
            (T "ClearFavoriteBuild"),
            (T "Back")
        )
        Show-MenuItems -Items $items -Accent
        $choice = Read-Choice (T "Choice") 1 $items.Count

        switch ($choice) {
            1 {
                $name = (Read-Host "  $(T 'BuildNamePrompt')").Trim()
                $pattern = (Read-Host "  $(T 'BuildPatternPrompt')").Trim()
                $checksum = (Read-Host "  $(T 'BuildChecksumPrompt')").Trim()
                $relUrl = (Read-Host "  $(T 'BuildReleaseUrlPrompt')").Trim()

                if ([string]::IsNullOrWhiteSpace($name) -or [string]::IsNullOrWhiteSpace($pattern)) {
                    Write-Line "  $(T 'BuildNamePatternRequired')" Yellow
                    Start-Sleep -Seconds 2
                    continue
                }

                if (@(Get-AllBuilds | Where-Object { $_.Name -eq $name }).Count -gt 0) {
                    Write-Line "  $(T 'DuplicateBuild')" Yellow
                    Start-Sleep -Seconds 2
                    continue
                }

                $script:CustomBuilds += [pscustomobject]@{
                    Name        = $name
                    Pattern     = $pattern
                    Checksum    = $checksum
                    ReleaseUrl  = $relUrl
                    AssetFilter = ""
                    IsLarp      = $false
                    IsCustom    = $true
                }
                Save-CustomBuilds -Builds $script:CustomBuilds
                Write-Line "  $(T 'BuildAdded')" Green
                Start-Sleep -Seconds 1
            }

            2 {
                if ($script:CustomBuilds.Count -eq 0) {
                    Write-Line "  $(T 'NoCustomBuilds')" Yellow
                    Start-Sleep -Seconds 1
                    continue
                }

                Show-MenuItems -Items @($script:CustomBuilds | ForEach-Object {
                    $uTag = if ($_.ReleaseUrl) { " • URL" } else { "" }
                    "$($_.Name) [$($_.Pattern)$uTag]"
                })
                $removeChoice = Read-Choice (T "Choice") 1 $script:CustomBuilds.Count
                $removed = $script:CustomBuilds[$removeChoice - 1]
                $script:CustomBuilds = @($script:CustomBuilds | Where-Object { $_.Name -ne $removed.Name })
                Save-CustomBuilds -Builds $script:CustomBuilds

                if ($removed.Name -in $script:Settings.Favorites) {
                    $script:Settings.Favorites = @($script:Settings.Favorites | Where-Object { $_ -ne $removed.Name })
                    Save-Settings
                }

                Write-Line "  $(T 'BuildDeleted')" Green
                Start-Sleep -Seconds 1
            }

            3 {
                $all = @(Get-AllBuilds)
                $labels = @($all | ForEach-Object {
                    $mark = if ($_.Name -in $script:Settings.Favorites) { "★" } else { "☆" }
                    "$mark $($_.Name)"
                })
                Show-MenuItems -Items $labels -Accent
                $favChoice = Read-Choice (T "Choice") 1 $all.Count
                $picked = $all[$favChoice - 1].Name

                if ($picked -in $script:Settings.Favorites) {
                    $script:Settings.Favorites = @($script:Settings.Favorites | Where-Object { $_ -ne $picked })
                }
                else {
                    $script:Settings.Favorites = @($script:Settings.Favorites) + @($picked)
                }
                Save-Settings
            }

            4 {
                $script:Settings.Favorites = @()
                $script:Settings.Favorite = ""
                Save-Settings
            }

            5 { return }
        }
    }
}

function Write-SettingRow {
    param([int]$Num, [string]$Label, [object]$StateValue = $null, [string]$BadgeText = "")
    $bColor = Get-ThemeColor "Border"
    $pColor = Get-ThemeColor "Primary"
    Write-Host "  │ " -NoNewline -ForegroundColor $bColor
    Write-Host ("{0,2}. " -f $Num) -NoNewline -ForegroundColor $pColor
    Write-Host $Label -NoNewline -ForegroundColor White

    if ($null -ne $StateValue) {
        $isOn = [bool]$StateValue
        $txt = if ($isOn) { T "OnLabel" } else { T "OffLabel" }
        $col = if ($isOn) { "Green" } else { "DarkGray" }
        Write-Host "  [" -NoNewline -ForegroundColor DarkGray
        Write-Host $txt -NoNewline -ForegroundColor $col
        Write-Host "]" -ForegroundColor DarkGray
    }
    elseif (-not [string]::IsNullOrEmpty($BadgeText)) {
        Write-Host "  [" -NoNewline -ForegroundColor DarkGray
        Write-Host $BadgeText -NoNewline -ForegroundColor $pColor
        Write-Host "]" -ForegroundColor DarkGray
    }
    else {
        Write-Host ""
    }
}

function Write-SettingGroupHeader {
    param([string]$Title)
    $bColor = Get-ThemeColor "Border"
    $pColor = Get-ThemeColor "Primary"
    Write-Host ""
    Write-Host "  ┌─ " -NoNewline -ForegroundColor $bColor
    Write-Host $Title -NoNewline -ForegroundColor $pColor
    Write-Host (" " + ("─" * [Math]::Max(2, ($script:BoxWidth - $Title.Length - 8)))) -ForegroundColor $bColor
}

function Manage-Settings {
    $themeOrder = @("Cyan", "Green", "Yellow", "Magenta")

    while ($true) {
        Show-Header
        Write-Section (T "SettingsTitle")

        $favFolderDisplay = if ($script:Settings.FavoriteFolder) { $script:Settings.FavoriteFolder } else { T "NotSet" }
        Write-Line ("  ★ $(T 'FavoriteFolder'): $favFolderDisplay") (Get-ThemeColor "Primary")

        Write-SettingGroupHeader (T "GrpFavorites")
        Write-SettingRow 1 (T "SetFavoriteFolder")
        Write-SettingRow 2 (T "ClearFavoriteFolder")
        Write-SettingRow 3 (T "OnlyFavoriteBuilds") $script:Settings.OnlyFavoriteBuild
        Write-SettingRow 4 (T "UseFavoriteFolder") $script:Settings.OnlyFavoriteFolder

        Write-SettingGroupHeader (T "GrpExtraction")
        Write-SettingRow 5 (T "AutoExtract") $script:Settings.AutoExtract
        Write-SettingRow 6 (T "CleanAfterExtract") $script:Settings.CleanAfterExtract
        Write-SettingRow 7 (T "PromptLaunch") $script:Settings.PromptLaunch
        Write-SettingRow 8 (T "SoundNotify") $script:Settings.SoundNotify
        Write-SettingRow 9 (T "AutoCloseSuccess") $script:Settings.AutoCloseSuccess

        Write-SettingGroupHeader (T "GrpAppearance")
        Write-SettingRow 10 (T "ColorTheme") $null $script:Settings.Theme
        Write-SettingRow 11 (T "QuietMode") (Test-Quiet)
        Write-SettingRow 12 (T "Language") $null $script:Settings.Language

        Write-SettingGroupHeader (T "GrpSystem")
        Write-SettingRow 13 (T "CreateShortcut")
        Write-SettingRow 14 (T "ToggleContextMenu") (Test-ZipContextMenu)
        Write-SettingRow 15 (T "BackupProfile")
        Write-SettingRow 16 (T "RestoreProfile")
        Write-SettingRow 17 (T "Back")

        $choice = Read-Choice (T "Choice") 1 17

        switch ($choice) {
            1 {
                try {
                    $script:Settings.FavoriteFolder = Prompt-FolderChoice -SectionTitle (T "SetFavoriteFolder")
                    Save-Settings
                }
                catch {
                    Write-Line "  $($_.Exception.Message)" Yellow
                    Start-Sleep -Seconds 1
                }
            }
            2 { $script:Settings.FavoriteFolder = ""; Save-Settings }
            3 { $script:Settings.OnlyFavoriteBuild = -not [bool]$script:Settings.OnlyFavoriteBuild; Save-Settings }
            4 { $script:Settings.OnlyFavoriteFolder = -not [bool]$script:Settings.OnlyFavoriteFolder; Save-Settings }
            5 { $script:Settings.AutoExtract = -not [bool]$script:Settings.AutoExtract; Save-Settings }
            6 { $script:Settings.CleanAfterExtract = -not [bool]$script:Settings.CleanAfterExtract; Save-Settings }
            7 { $script:Settings.PromptLaunch = -not [bool]$script:Settings.PromptLaunch; Save-Settings }
            8 { $script:Settings.SoundNotify = -not [bool]$script:Settings.SoundNotify; Save-Settings }
            9 { $script:Settings.AutoCloseSuccess = -not [bool]$script:Settings.AutoCloseSuccess; Save-Settings }
            10 {
                $idx = [Array]::IndexOf($themeOrder, [string]$script:Settings.Theme)
                $nextIdx = ($idx + 1) % $themeOrder.Count
                $script:Settings.Theme = $themeOrder[$nextIdx]
                Save-Settings
            }
            11 { Set-Quiet -Enabled (-not (Test-Quiet)) }
            12 {
                $script:Settings.Language = if ($script:Settings.Language -eq "EN") { "RU" } else { "EN" }
                $script:Language = $script:Settings.Language
                Save-Settings
            }
            13 {
                try {
                    New-DesktopShortcut
                    Write-Line ("  " + (T "ShortcutCreated")) Green
                }
                catch {
                    Write-Line "  $(T 'Error'): $($_.Exception.Message)" Red
                }
                Start-Sleep -Seconds 1
            }
            14 {
                try {
                    if (Test-ZipContextMenu) {
                        Uninstall-ZipContextMenu
                        Write-Line ("  " + (T "ContextRemoved")) Yellow
                    }
                    else {
                        Install-ZipContextMenu
                        Write-Line ("  " + (T "ContextInstalled")) Green
                    }
                }
                catch {
                    Write-Line "  $(T 'Error'): $($_.Exception.Message)" Red
                }
                Start-Sleep -Seconds 1
            }
            15 {
                try {
                    $dest = Prompt-FolderChoice -SectionTitle (T "BackupProfile")
                    $zipFile = Export-ProfileBackup -DestFolder $dest
                    Write-Line "  ✓ $(T 'BackupSaved'): $zipFile" Green
                }
                catch {
                    Write-Line "  ✗ $(T 'Error'): $($_.Exception.Message)" Red
                }
                Start-Sleep -Seconds 2
            }
            16 {
                try {
                    $bZip = (Read-Host "  $(T 'EnterBackupZip')").Trim('"').Trim()
                    if (-not (Test-Path -LiteralPath $bZip -PathType Leaf)) { throw (T "FolderNotFound") }
                    Import-ProfileBackup -ZipPath $bZip
                    Write-Line "  ✓ $(T 'ProfileRestored')" Green
                }
                catch {
                    Write-Line "  ✗ $(T 'Error'): $($_.Exception.Message)" Red
                }
                Start-Sleep -Seconds 2
            }
            17 { return }
        }
    }
}

function Show-Logs {
    Show-Header
    Write-Section (T "LogsTitle")

    $filterLabels = @(
        (T "FilterAll"),
        (T "FilterSuccess"),
        (T "FilterMismatch"),
        (T "FilterErrors"),
        (T "ExportCsv"),
        (T "ClearLog"),
        (T "Back")
    )
    Show-MenuItems -Items $filterLabels -Accent
    $filterChoice = Read-Choice (T "FilterPrompt") 1 7

    if ($filterChoice -eq 7) { return }

    if ($filterChoice -eq 5) {
        if ($script:LogEntries.Count -eq 0) {
            Write-Line "  $(T 'NoLogEntries')" Yellow
        }
        else {
            $csvPath = Join-Path $script:BaseFolder ("CheckSumm_Report_" + (Get-Date -Format "yyyyMMdd_HHmmss") + ".csv")
            $script:LogEntries | Export-Csv -LiteralPath $csvPath -NoTypeInformation -Delimiter ";" -Encoding UTF8
            Write-Line "  $(T 'LogExported'): $csvPath" Green
        }
        Read-Host "  $(T 'Continue')"
        return
    }

    if ($filterChoice -eq 6) {
        if (Test-Path -LiteralPath $script:LogFile -PathType Leaf) {
            Remove-Item -LiteralPath $script:LogFile -Force
        }
        $script:LogEntries = @()
        Write-Line "  $(T 'LogCleared')" Green
        Read-Host "  $(T 'Continue')"
        return
    }

    $filterMap = @{ 1="ALL"; 2="OK"; 3="MISMATCH"; 4="ERROR" }
    $filter = $filterMap[$filterChoice]

    $entries = @($script:LogEntries)
    if ($filter -ne "ALL") {
        $entries = @($entries | Where-Object { $_.Result -eq $filter })
    }

    Write-Host ""
    if ($entries.Count -eq 0) {
        Write-Line "  $(T 'NoLogEntries')" Yellow
    }
    else {
        foreach ($entry in $entries) {
            $color = if ($entry.Result -eq "OK") { "Green" } elseif ($entry.Result -eq "MISMATCH") { "Red" } else { "Yellow" }
            Write-Line ("  {0} | {1,-8} | {2} | {3}" -f $entry.Date, $entry.Result, $entry.Build, $entry.Archive) $color
        }
    }

    Write-Host ""
    Write-Separator
    $successCount = @($script:LogEntries | Where-Object { $_.Result -eq "OK" }).Count
    $mismatchCount = @($script:LogEntries | Where-Object { $_.Result -eq "MISMATCH" }).Count
    $errorCount = @($script:LogEntries | Where-Object { $_.Result -eq "ERROR" }).Count

    Write-Line ("  {0}: {1} | {2}: {3} | {4}: {5}" -f
        (T "Passed"), $successCount, (T "Mismatches"), $mismatchCount, (T "Errors"), $errorCount) (Get-ThemeColor "Primary")

    Read-Host "  $(T 'Continue')"
}

function Wait-OrAutoClose {
    param([bool]$CanAutoClose)
    if ($CanAutoClose -and $script:Settings.AutoCloseSuccess) {
        Write-Host ""
        for ($s = 3; $s -ge 1; $s--) {
            Write-Host "`r  $(T 'AutoCloseNotice') $s... " -NoNewline -ForegroundColor Green
            Start-Sleep -Seconds 1
        }
        Write-Host ""
        return $true
    }
    Write-Host ""
    Read-Host "  $(T 'PressEnter')"
    return $false
}

try {
    $validDroppedZips = @()
    $droppedChecksum = $null
    if ($DroppedPaths -and $DroppedPaths.Count -gt 0) {
        foreach ($p in $DroppedPaths) {
            if (-not [string]::IsNullOrWhiteSpace($p) -and (Test-Path -LiteralPath $p -PathType Leaf)) {
                $item = Get-Item -LiteralPath $p
                if ($item.Extension -eq ".zip") {
                    $validDroppedZips += $item
                }
                elseif ($item.Extension -in @(".txt", "") -or $item.Name -match "SHA256|checksum") {
                    $droppedChecksum = $item
                }
            }
        }
    }

    if ($validDroppedZips.Count -gt 0) {
        Show-Header
        Write-Section (T "DragDropMode")
        $folder = $validDroppedZips[0].DirectoryName
        $detectedBuild = Detect-BuildByArchiveName -ArchiveName $validDroppedZips[0].Name
        $res = Run-VerificationBatch -Archives $validDroppedZips -Build $detectedBuild -Folder $folder -PreselectedChecksum $droppedChecksum
        $null = Wait-OrAutoClose -CanAutoClose (-not $res.HasIssues)
        exit 0
    }

    if (-not (Test-Quiet)) {
        $statusText = "$(T 'Loading') ($((Get-AllBuilds).Count) builds, $($script:LogEntries.Count) logs)"
        for ($i = 0; $i -lt 20; $i++) {
            $percent = [int](($i + 1) / 20 * 100)
            Write-Progress -Activity "CheckSumm $($script:AppVersion)" -Status $statusText -PercentComplete $percent
            Start-Sleep -Milliseconds 35
        }
        Write-Progress -Activity "CheckSumm $($script:AppVersion)" -Completed
    }

    while ($true) {
        Show-Header
        Show-Dashboard

        $hasLast = (-not [string]::IsNullOrWhiteSpace($script:Settings.LastBuild)) -and (-not [string]::IsNullOrWhiteSpace($script:Settings.LastFolder))
        $bColor = Get-ThemeColor "Border"
        $pColor = Get-ThemeColor "Primary"

        # Выделенный блок ОСНОВНЫХ ДЕЙСТВИЙ
        Write-Host ""
        Write-Host ("  ╔═ " + (T "PrimaryActions") + " " + ("═" * [Math]::Max(2, ($script:BoxWidth - (T "PrimaryActions").Length - 8))) + "╗") -ForegroundColor $bColor

        if ($hasLast) {
            $lastShort = Split-Path $script:Settings.LastFolder -Leaf
            Write-Host "  ║ " -NoNewline -ForegroundColor $bColor
            Write-Host "[0] " -NoNewline -ForegroundColor Yellow
            Write-Host ("$(T 'RepeatLastCheck') [$($script:Settings.LastBuild) • $lastShort]".PadRight($script:BoxWidth - 10)) -NoNewline -ForegroundColor White
            Write-Host "║" -ForegroundColor $bColor
        }

        $coreItems = @(
            @{ Num = 1; Label = (T "CheckArchives"); Tag = "SHA-256" }
            @{ Num = 2; Label = (T "CheckFavoriteUpdates"); Tag = "RELEASES" }
            @{ Num = 3; Label = (T "FolderManifestMenu"); Tag = "AUDIT" }
        )

        foreach ($ci in $coreItems) {
            $left = "[$($ci.Num)] $($ci.Label)"
            $right = "[$($ci.Tag)]"
            $space = [Math]::Max(1, ($script:BoxWidth - 6 - $left.Length - $right.Length))
            Write-Host "  ║ " -NoNewline -ForegroundColor $bColor
            Write-Host "[$($ci.Num)] " -NoNewline -ForegroundColor $pColor
            Write-Host "$($ci.Label)$(' ' * $space)" -NoNewline -ForegroundColor White
            Write-Host $right -NoNewline -ForegroundColor Green
            Write-Host " ║" -ForegroundColor $bColor
        }

        Write-Host ("  ╚" + ("═" * ($script:BoxWidth - 4)) + "╝") -ForegroundColor $bColor

        # Второстепенный блок ИНСТРУМЕНТОВ И НАСТРОЕК
        Write-Host ""
        Write-Host "  ── $(T 'ToolsAndSystem') ──" -ForegroundColor DarkGray
        $toolItems = @(
            (T "GenerateChecksums"),
            (T "ManageBuilds"),
            (T "ManageSettings"),
            (T "ViewLogs"),
            (T "Changelog"),
            (T "Exit")
        )
        Show-MenuItems -Items $toolItems -StartIndex 4

        $minChoice = if ($hasLast) { 0 } else { 1 }
        $choice = Read-Choice (T "Choice") $minChoice 9

        switch ($choice) {
            0 {
                try {
                    $res = Invoke-RepeatLastCheck
                    if (Wait-OrAutoClose -CanAutoClose (-not $res.HasIssues)) { exit 0 }
                }
                catch {
                    Write-Line "  $(T 'Error'): $($_.Exception.Message)" Red
                    Read-Host "  $(T 'PressEnter')"
                }
            }
            1 {
                try {
                    $res = Invoke-Checks
                    if (Wait-OrAutoClose -CanAutoClose (-not $res.HasIssues)) { exit 0 }
                }
                catch {
                    Write-Line "  $(T 'Error'): $($_.Exception.Message)" Red
                    Read-Host "  $(T 'PressEnter')"
                }
            }
            2 { Invoke-FavoriteUpdates }
            3 { Invoke-FolderManifestMenu }
            4 { Invoke-GenerateChecksums }
            5 { Manage-Builds }
            6 { Manage-Settings }
            7 { Show-Logs }
            8 { Show-Changelog }
            9 { break }
        }

        if ($choice -eq 9) { break }
    }
}
finally {
    Write-Host ""
    Write-Line "  $(T 'Closed')" (Get-ThemeColor "Primary")
}
