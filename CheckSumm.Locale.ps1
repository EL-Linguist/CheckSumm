#requires -Version 5.1
# CheckSumm.Locale.ps1 — Localization (EN/RU), UI Helpers & Full Changelog (v2.3.0)
# Save in UTF-8 with BOM

$script:BoxWidth = 68

$script:Strings = @{
    EN = @{
        Header="SHA-256 ARCHIVE & RELEASE VERIFIER"
        MainMenu="MAIN MENU"
        PrimaryActions="CORE ACTIONS"
        ToolsAndSystem="TOOLS & CONFIGURATION"
        BuildSelection="SELECT BUILD"
        FolderSelection="SELECT FOLDER"
        ArchiveSelection="SELECT ARCHIVES"
        ChecksumSelection="CHECKSUM SOURCE"
        Results="VERIFICATION RESULTS"
        SettingsTitle="SETTINGS"
        BuildsTitle="BUILD MANAGEMENT"
        LogsTitle="LOG & STATISTICS"
        ChangelogTitle="FULL CHANGELOG (1.5.0 - 2.3.0)"
        ReleasesTitle="FAVORITE BUILDS RELEASE TRACKER"
        ManifestTitle="FOLDER INTEGRITY AUDIT"

        RepeatLastCheck="Repeat last check"
        CheckArchives="Verify ZIP archives"
        CheckFavoriteUpdates="Check updates & download favorite builds"
        FolderManifestMenu="Folder integrity check (Manifest)"
        GenerateChecksums="Generate SHA256SUMS.txt"
        ManageBuilds="Manage builds & favorites"
        ManageSettings="Settings"
        ViewLogs="Log & statistics"
        Changelog="Changelog"
        Exit="Exit"
        Back="Back"
        Choice="Select"
        Continue="Press Enter to continue"
        PressEnter="Press Enter to return to menu"
        PromptInput="❯"

        Desktop="Desktop"
        Downloads="Downloads"
        Documents="Documents"
        ManualPath="Enter path manually"
        DefaultFolder="Desktop CHECKSUMM folder (default)"
        EnterFolderPath="Enter full folder path"
        SelectedCount="Selected"

        EnterArchiveSelection="Enter comma-separated numbers or ALL for every archive."
        ArchiveNumbersPrompt="Numbers or ALL"
        InvalidChoice="Invalid selection."
        InvalidArchiveSelection="Invalid selection. Enter listed numbers or ALL."
        NoArchives="No ZIP files found in the folder for pattern"

        EnterChecksumName="Enter local filename or full path"
        PasteClipboardHash="Paste SHA-256 hash or read from clipboard"
        EnterRemoteUrl="Enter direct URL to SHA256SUMS.txt"
        ChecksumNamePrompt="Checksum filename or full path"
        ClipboardHashPrompt="Paste 64-char SHA-256 (or press Enter to read clipboard)"
        RemoteUrlPrompt="Direct URL to SHA256SUMS.txt"
        InvalidHashFormat="Invalid SHA-256 format. Expected 64 hex characters."
        FetchingRemote="Fetching remote checksums..."
        ChecksumMissing="Checksum file not found"
        ChecksumEntryMissing="No valid SHA-256 entry found for"
        LarpChecksumMissing="Individual checksum file not found for"
        AutoChecksumUsed="Auto-detected checksum file"
        DroppedChecksumUsed="Using dropped checksum file"
        ChecksumFileNotSpecified="Checksum filename was not specified."
        SimilarFiles="Hint: similar files found in folder"
        CheckChecksumLocation="Hint: make sure checksum file is beside the ZIP."

        Verifying="Checking"
        HashMatches="HASH MATCHES"
        HashMismatch="HASH MISMATCH"
        ExpectedHash="Expected"
        ActualHash="Actual"
        Error="Error"
        WarningMismatch="WARNING: checksum mismatch! DO NOT USE this archive"
        LogSaved="Log saved to"
        Passed="Passed"
        Mismatches="Mismatches"
        Errors="Errors"

        AuditScanning="Auditing ZIP contents..."
        AuditDanger="SECURITY WARNING: archive contains executable scripts"
        AuditExeFound="Found executable inside archive"
        Extracting="Extracting (smart unwrap)..."
        ExtractedTo="Extracted to"
        MovedToRecycle="Archive moved to Windows Recycle Bin"
        LaunchPrompt="Launch executable now? (Y/N)"
        Launching="Launching"
        AutoCloseNotice="All checks passed! Closing in"

        GrpFavorites="FAVORITES & FILTERS"
        GrpExtraction="EXTRACTION & POST-ACTIONS"
        GrpAppearance="APPEARANCE & INTERFACE"
        GrpSystem="SYSTEM, CONTEXT MENU & BACKUPS"

        SetFavoriteFolder="Set favorite folder"
        ClearFavoriteFolder="Clear favorite folder"
        OnlyFavoriteBuilds="Filter by favorite builds only"
        UseFavoriteFolder="Use favorite folder automatically"
        AutoExtract="Auto-extract ZIP on valid hash"
        CleanAfterExtract="Move verified ZIP to Recycle Bin after extract"
        PromptLaunch="Prompt to launch executable after extract"
        SoundNotify="Completion sound notification"
        AutoCloseSuccess="Auto-close window (3s) on 100% success"
        ColorTheme="Color theme"
        QuietMode="Quiet mode"
        Language="Language"
        CreateShortcut="Create Desktop shortcut (Launch & Drag-and-Drop)"
        ToggleContextMenu="Windows Explorer right-click menu (.zip)"
        BackupProfile="Export profile backup (ZIP)"
        RestoreProfile="Restore profile from backup (ZIP)"

        ShortcutCreated="Shortcut CheckSumm.lnk created on Desktop."
        ContextInstalled="Context menu 'CheckSumm: Verify SHA-256' added for .zip files."
        ContextRemoved="Context menu entry removed."
        BackupSaved="Profile backup saved to"
        ProfileRestored="Profile settings and logs restored!"
        EnterBackupZip="Enter full path to CheckSumm_Profile_*.zip"

        OnLabel="ON"
        OffLabel="OFF"
        NotSet="not set"
        FavoriteBuildsLabel="Favorite builds"
        FavoriteFolder="Favorite folder"
        EnterFavoriteFolder="Enter favorite folder path"
        FolderNotFound="Folder not found"

        AddBuild="Add custom build"
        DeleteBuild="Delete custom build"
        ToggleFavoriteBuild="Toggle favorite build (multi-select)"
        ClearFavoriteBuild="Clear all favorites"
        BuildNamePrompt="Build name"
        BuildPatternPrompt="ZIP pattern (e.g. MyBuild*.zip)"
        BuildChecksumPrompt="Default checksum filename (optional, leave blank to choose)"
        BuildReleaseUrlPrompt="Official releases URL for update checks (optional, e.g. GitHub/GTA Hub)"
        BuildNamePatternRequired="Build name and ZIP pattern are required."
        DuplicateBuild="A build with that name already exists."
        NoCustomBuilds="No custom builds added yet."
        BuildAdded="Custom build added."
        BuildDeleted="Custom build deleted."
        NoAvailableBuilds="No builds available. Check your favorite builds filter."

        NoFavoriteReleases="No favorite builds have a Release URL configured."
        FetchingReleases="Checking releases for"
        SelectBuildForReleases="Select a favorite build to view & download releases"
        SelectReleaseToDownload="Select release number to download & verify (or 0 to go back)"
        Downloading="Downloading"
        DownloadComplete="Download complete. Running verification..."
        NoDirectZip="Direct ZIP link not found on page; opening URL in browser..."
        StableTag="STABLE"
        BetaTag="BETA / TEST"
        FetchFailed="Failed to fetch releases"

        CreateManifest="Create folder snapshot (CheckSumm.manifest.json)"
        VerifyManifest="Verify folder against CheckSumm.manifest.json"
        ManifestCreated="Snapshot created"
        ManifestSummary="Audit complete — OK: {0} | Modified: {1} | Missing: {2}"

        FilterPrompt="Select log filter"
        FilterAll="All entries"
        FilterSuccess="Successful checks"
        FilterMismatch="Mismatches"
        FilterErrors="Errors"
        ExportCsv="Export log to CSV"
        ClearLog="Clear log history"
        LogExported="CSV report saved to"
        LogCleared="Log history cleared."
        NoLogEntries="No log entries found."
        Loading="Initializing CheckSumm"
        Closed="Session finished."
        FavoriteLabel="favorite"
        CustomLabel="custom"
        BuiltInCannotDelete="Built-in presets cannot be deleted."
        CustomSavedBesideScript="Custom builds are saved in CheckSumm.builds.json."
        GenSumsCreated="Generated checksum file"
        DragDropMode="QUICK VERIFICATION MODE"
        DashBuilds="Favorites"
        DashFolder="Folder"
        DashStats="Checks"
        FunMessages=@(
            "Hash matched. Archive passed integrity check."
            "SHA-256 verified: file is authentic and untouched."
            "Verification passed. Everything looks clean!"
            "Checksum confirmed — safe to proceed."
        )
    }

    RU = @{
        Header="ПРОВЕРКА SHA-256 АРХИВОВ И РЕЛИЗОВ"
        MainMenu="ГЛАВНОЕ МЕНЮ"
        PrimaryActions="ОСНОВНЫЕ ДЕЙСТВИЯ"
        ToolsAndSystem="ИНСТРУМЕНТЫ И НАСТРОЙКИ"
        BuildSelection="ВЫБОР СБОРКИ"
        FolderSelection="ВЫБОР ПАПКИ"
        ArchiveSelection="ВЫБОР АРХИВОВ"
        ChecksumSelection="ИСТОЧНИК КОНТРОЛЬНЫХ СУММ"
        Results="РЕЗУЛЬТАТЫ ПРОВЕРКИ"
        SettingsTitle="НАСТРОЙКИ"
        BuildsTitle="УПРАВЛЕНИЕ СБОРКАМИ"
        LogsTitle="ЖУРНАЛ И СТАТИСТИКА"
        ChangelogTitle="ПОЛНЫЙ ЖУРНАЛ ИЗМЕНЕНИЙ (1.5.0 - 2.3.0)"
        ReleasesTitle="ПРОВЕРКА ОБНОВЛЕНИЙ ИЗБРАННЫХ СБОРОК"
        ManifestTitle="АУДИТ ЦЕЛОСТНОСТИ ПАПКИ"

        RepeatLastCheck="Повторить последнюю проверку"
        CheckArchives="Проверить ZIP-архивы"
        CheckFavoriteUpdates="Обновления и скачивание избранных сборок"
        FolderManifestMenu="Проверка целостности папки (Манифест)"
        GenerateChecksums="Создать SHA256SUMS.txt для архивов"
        ManageBuilds="Управление сборками и избранным"
        ManageSettings="Настройки"
        ViewLogs="Журнал и статистика"
        Changelog="Журнал изменений"
        Exit="Выход"
        Back="Назад"
        Choice="Выбор"
        Continue="Нажми Enter, чтобы продолжить"
        PressEnter="Нажми Enter, чтобы вернуться в меню"
        PromptInput="❯"

        Desktop="Рабочий стол"
        Downloads="Загрузки"
        Documents="Документы"
        ManualPath="Указать путь вручную"
        DefaultFolder="Папка CHECKSUMM на рабочем столе (по умолчанию)"
        EnterFolderPath="Введите полный путь к папке"
        SelectedCount="Выбрано"

        EnterArchiveSelection="Введи номера через запятую или ALL для всех архивов."
        ArchiveNumbersPrompt="Номера или ALL"
        InvalidChoice="Некорректный выбор."
        InvalidArchiveSelection="Не понял выбор. Введи номера из списка или ALL."
        NoArchives="В папке не найдены ZIP-файлы по шаблону"

        EnterChecksumName="Ввести имя файла или полный путь"
        PasteClipboardHash="Вставить хеш или взять из буфера обмена"
        EnterRemoteUrl="Скачать SHA256SUMS.txt по прямой URL-ссылке"
        ChecksumNamePrompt="Имя checksum-файла или полный путь"
        ClipboardHashPrompt="Вставь 64-символьный SHA-256 (или нажми Enter для чтения буфера)"
        RemoteUrlPrompt="Прямая ссылка на SHA256SUMS.txt"
        InvalidHashFormat="Неверный формат SHA-256. Нужно ровно 64 hex-символа."
        FetchingRemote="Загружаю контрольные суммы по ссылке..."
        ChecksumMissing="Файл контрольных сумм не найден"
        ChecksumEntryMissing="В файле не найдена строка с корректным SHA-256 для"
        LarpChecksumMissing="Индивидуальный checksum-файл не найден для"
        AutoChecksumUsed="Автоматически выбран файл"
        DroppedChecksumUsed="Использую перетащенный файл хешей"
        ChecksumFileNotSpecified="Имя checksum-файла не указано."
        SimilarFiles="Подсказка: в папке найдены похожие файлы"
        CheckChecksumLocation="Подсказка: проверь, что checksum-файл лежит рядом с ZIP."

        Verifying="Проверяю"
        HashMatches="ХЕШ СОВПАДАЕТ"
        HashMismatch="ХЕШ НЕ СОВПАДАЕТ"
        ExpectedHash="Ожидался"
        ActualHash="Получен"
        Error="Ошибка"
        WarningMismatch="ВНИМАНИЕ: контрольные суммы не совпадают! НЕ ИСПОЛЬЗУЙТЕ этот архив"
        LogSaved="Журнал сохранён в"
        Passed="Совпадений"
        Mismatches="Несовпадений"
        Errors="Ошибок"

        AuditScanning="Проверяю содержимое ZIP..."
        AuditDanger="ВНИМАНИЕ БЕЗОПАСНОСТИ: внутри архива найдены скрипты"
        AuditExeFound="Внутри архива обнаружен исполняемый файл"
        Extracting="Распаковываю (без дублирования папок)..."
        ExtractedTo="Распаковано в"
        MovedToRecycle="Архив отправлен в Корзину Windows"
        LaunchPrompt="Запустить лаунчер сейчас? (Y/N)"
        Launching="Запускаю"
        AutoCloseNotice="Всё совпало! Закрытие через"

        GrpFavorites="ИЗБРАННОЕ И ФИЛЬТРЫ"
        GrpExtraction="РАСПАКОВКА, КОРЗИНА И ДЕЙСТВИЯ"
        GrpAppearance="ВНЕШНИЙ ВИД И ИНТЕРФЕЙС"
        GrpSystem="СИСТЕМА, КОНТЕКСТНОЕ МЕНЮ И БЭКАП"

        SetFavoriteFolder="Задать избранную папку"
        ClearFavoriteFolder="Очистить избранную папку"
        OnlyFavoriteBuilds="Фильтр: только избранные сборки"
        UseFavoriteFolder="Автовыбор избранной папки"
        AutoExtract="Автораспаковка при совпадении хеша"
        CleanAfterExtract="Отправлять проверенный ZIP в Корзину после распаковки"
        PromptLaunch="Предлагать запуск лаунчера после распаковки"
        SoundNotify="Звуковое уведомление по завершении"
        AutoCloseSuccess="Автозакрытие окна (3 сек) при 100% успехе"
        ColorTheme="Цветовая тема оформления"
        QuietMode="Тихий режим"
        Language="Язык"
        CreateShortcut="Создать ярлык на рабочем столе (Запуск и Drag-and-Drop)"
        ToggleContextMenu="Пункт в меню правой кнопки мыши Windows (.zip)"
        BackupProfile="Создать бэкап настроек и логов (ZIP)"
        RestoreProfile="Восстановить профиль из бэкапа (ZIP)"

        ShortcutCreated="Ярлык CheckSumm.lnk создан на рабочем столе."
        ContextInstalled="Пункт 'CheckSumm: Verify SHA-256' добавлен в меню ПКМ для .zip."
        ContextRemoved="Пункт удалён из контекстного меню."
        BackupSaved="Бэкап профиля сохранён в"
        ProfileRestored="Настройки, сборки и журнал успешно восстановлены!"
        EnterBackupZip="Введите полный путь к архиву CheckSumm_Profile_*.zip"

        OnLabel="ВКЛ"
        OffLabel="ВЫКЛ"
        NotSet="не задана"
        FavoriteBuildsLabel="Избранные сборки"
        FavoriteFolder="Избранная папка"
        EnterFavoriteFolder="Введите путь к избранной папке"
        FolderNotFound="Папка не найдена"

        AddBuild="Добавить пользовательскую сборку"
        DeleteBuild="Удалить пользовательскую сборку"
        ToggleFavoriteBuild="Добавить / убрать из избранного (мультивыбор)"
        ClearFavoriteBuild="Снять все отметки избранного"
        BuildNamePrompt="Название сборки"
        BuildPatternPrompt="Шаблон ZIP (например, MyBuild*.zip)"
        BuildChecksumPrompt="Имя checksum-файла по умолчанию (необязательно)"
        BuildReleaseUrlPrompt="Ссылка на страницу релизов для проверки обновлений (необязательно)"
        BuildNamePatternRequired="Название и шаблон не должны быть пустыми."
        DuplicateBuild="Сборка с таким названием уже существует."
        NoCustomBuilds="Пользовательских сборок пока нет."
        BuildAdded="Пользовательская сборка добавлена."
        BuildDeleted="Пользовательская сборка удалена."
        NoAvailableBuilds="Нет доступных сборок. Проверь фильтр избранного."

        NoFavoriteReleases="У выбранных избранных сборок не указаны ссылки на релизы."
        FetchingReleases="Проверяю релизы для"
        SelectBuildForReleases="Выбери избранную сборку для просмотра и скачивания обновлений"
        SelectReleaseToDownload="Введи номер релиза для скачивания и проверки (или 0 для выхода)"
        Downloading="Скачиваю"
        DownloadComplete="Скачивание завершено. Запускаю проверку..."
        NoDirectZip="Прямая ссылка на ZIP не найдена; открываю страницу в браузере..."
        StableTag="СТАБИЛЬНЫЙ"
        BetaTag="БЕТА / ТЕСТ"
        FetchFailed="Не удалось получить список релизов"

        CreateManifest="Создать слепок папки (CheckSumm.manifest.json)"
        VerifyManifest="Проверить папку по CheckSumm.manifest.json"
        ManifestCreated="Слепок файлов создан"
        ManifestSummary="Аудит завершён — Целых: {0} | Изменено: {1} | Пропало: {2}"

        FilterPrompt="Выбери фильтр журнала"
        FilterAll="Все записи"
        FilterSuccess="Успешные проверки"
        FilterMismatch="Несовпадения"
        FilterErrors="Ошибки"
        ExportCsv="Экспортировать отчёт в CSV"
        ClearLog="Очистить историю журнала"
        LogExported="CSV-отчёт сохранён в"
        LogCleared="История журнала очищена."
        NoLogEntries="Записей журнала нет."
        Loading="Инициализация CheckSumm"
        Closed="Работа программы завершена."
        FavoriteLabel="избранное"
        CustomLabel="пользовательская"
        BuiltInCannotDelete="Встроенные пресеты нельзя удалить."
        CustomSavedBesideScript="Пользовательские сборки хранятся в CheckSumm.builds.json."
        GenSumsCreated="Создан файл контрольных сумм"
        DragDropMode="РЕЖИМ БЫСТРОЙ ПРОВЕРКИ"
        DashBuilds="Избранное"
        DashFolder="Папка"
        DashStats="Проверок"
        FunMessages=@(
            "Хеш совпал. Архив прошёл контроль качества."
            "SHA-256 подтверждает: файл не изменился."
            "Проверка пройдена. Всё чётко!"
            "Контрольная сумма на месте — можно выдыхать."
        )
    }
}

function T([string]$Key) {
    return $script:Strings[$script:Language][$Key]
}

function Write-Line {
    param([string]$Text="", [ConsoleColor]$Color=[ConsoleColor]::Gray)
    Write-Host $Text -ForegroundColor $Color
}

function Write-Separator {
    Write-Host ("  " + ("─" * ($script:BoxWidth - 4))) -ForegroundColor (Get-ThemeColor "Border")
}

function Write-Section {
    param([string]$Title)
    $inner = $script:BoxWidth - 6
    $padded = ("  " + $Title).PadRight($inner)
    $bColor = Get-ThemeColor "Border"
    $pColor = Get-ThemeColor "Primary"
    Write-Host ""
    Write-Host ("  ┌" + ("─" * $inner) + "┐") -ForegroundColor $bColor
    Write-Host "  │" -NoNewline -ForegroundColor $bColor
    Write-Host $padded -NoNewline -ForegroundColor $pColor
    Write-Host "│" -ForegroundColor $bColor
    Write-Host ("  └" + ("─" * $inner) + "┘") -ForegroundColor $bColor
}

function Show-Header {
    Clear-Host
    $inner = $script:BoxWidth - 2
    $border = "═" * $inner
    $bColor = Get-ThemeColor "Border"
    $pColor = Get-ThemeColor "Primary"

    Write-Host ("╔" + $border + "╗") -ForegroundColor $bColor

    $brand = "C H E C K S U M M"
    $lineBrand = $brand.PadLeft([int](($inner + $brand.Length) / 2)).PadRight($inner)
    Write-Host "║" -NoNewline -ForegroundColor $bColor
    Write-Host $lineBrand -NoNewline -ForegroundColor White
    Write-Host "║" -ForegroundColor $bColor

    $title = [string](T "Header")
    $line = $title.PadLeft([int](($inner + $title.Length) / 2)).PadRight($inner)
    Write-Host "║" -NoNewline -ForegroundColor $bColor
    Write-Host $line -NoNewline -ForegroundColor $pColor
    Write-Host "║" -ForegroundColor $bColor

    $version = "v$($script:AppVersion)  •  PowerShell 5.1 SHA-256 Engine"
    $line = $version.PadLeft([int](($inner + $version.Length) / 2)).PadRight($inner)
    Write-Host "║" -NoNewline -ForegroundColor $bColor
    Write-Host $line -NoNewline -ForegroundColor DarkGray
    Write-Host "║" -ForegroundColor $bColor

    Write-Host ("╚" + $border + "╝") -ForegroundColor $bColor
}

function Show-Dashboard {
    $favs = @($script:Settings.Favorites)
    $favStr = if ($favs.Count -gt 0) {
        if ($favs.Count -le 2) { $favs -join ", " } else { "$($favs[0]) +$($favs.Count - 1)" }
    } else { T "NotSet" }

    $folderStr = if ($script:Settings.FavoriteFolder) { Split-Path $script:Settings.FavoriteFolder -Leaf } else { T "NotSet" }
    $okCount = @($script:LogEntries | Where-Object { $_.Result -eq "OK" }).Count
    $totalCount = $script:LogEntries.Count

    $bColor = Get-ThemeColor "Border"
    Write-Host "  ★ " -NoNewline -ForegroundColor Yellow
    Write-Host "$(T 'DashBuilds'): " -NoNewline -ForegroundColor DarkGray
    Write-Host "$favStr" -NoNewline -ForegroundColor White
    Write-Host "  │  " -NoNewline -ForegroundColor $bColor
    Write-Host "$(T 'DashFolder'): " -NoNewline -ForegroundColor DarkGray
    Write-Host "$folderStr" -NoNewline -ForegroundColor White
    Write-Host "  │  " -NoNewline -ForegroundColor $bColor
    Write-Host "$(T 'DashStats'): " -NoNewline -ForegroundColor DarkGray
    Write-Host "$okCount/$totalCount" -ForegroundColor Green
}

function Show-MenuItems {
    param([string[]]$Items, [int]$StartIndex = 1, [switch]$Accent)
    $pColor = Get-ThemeColor "Primary"
    for ($i = 0; $i -lt $Items.Count; $i++) {
        $num = $StartIndex + $i
        if ($Accent) {
            Write-Host ("  [{0}] " -f $num) -NoNewline -ForegroundColor $pColor
            Write-Host $Items[$i] -ForegroundColor White
        }
        else {
            Write-Host ("   {0}. " -f $num) -NoNewline -ForegroundColor DarkGray
            Write-Host $Items[$i] -ForegroundColor Gray
        }
    }
}

function Read-Choice {
    param([string]$Prompt, [int]$Min, [int]$Max)
    $pColor = Get-ThemeColor "Primary"
    while ($true) {
        Write-Host ""
        Write-Host "  $(T 'PromptInput') $Prompt [$Min-$Max]: " -NoNewline -ForegroundColor $pColor
        $value = Read-Host
        $number = 0
        if ([int]::TryParse($value, [ref]$number) -and $number -ge $Min -and $number -le $Max) {
            return $number
        }
        Write-Line ("  " + (T "InvalidChoice")) Yellow
    }
}

function Show-Changelog {
    Show-Header
    Write-Section (T "ChangelogTitle")
    $pColor = Get-ThemeColor "Primary"

    $versions = @(
        @{ Ver = "2.3.0 (Current)"; Notes = @(
            "English set as primary default language + CheckSumm.settings.default.json preset."
            "Multi-select favorite builds with official release URLs (GitHub & GTA Hub) + optional ReleaseUrl for custom builds."
            "Direct release downloader with automatic SHA-256 verification."
            "Folder integrity snapshots (CheckSumm.manifest.json) to detect modified or quarantined files."
            "Windows Explorer right-click context menu integration (.zip) & ZIP profile backup/restore."
            "Redesigned main menu with highlighted Core Actions and visual category blocks."
        )}
        @{ Ver = "2.2.0"; Notes = @(
            "Added 1-click Repeat Last Check option in Main Menu."
            "Added live release checker for VODKA Continued on GTA Hub."
            "Added optional 3-second auto-close timer when 100% of archives pass."
        )}
        @{ Ver = "2.0.0 — 2.1.0"; Notes = @(
            "Modular architecture split into CheckSumm.Core.ps1 and CheckSumm.ps1."
            "Grouped Settings into visual tree categories with colored [ON]/[OFF] badges and 4 color themes."
            "Verified ZIP archives can now be sent directly to the Windows Recycle Bin after extraction."
            "Removed redundant CHECKSUMM folder creation button and hardened settings migration."
        )}
        @{ Ver = "1.9.0"; Notes = @(
            "Smart Drag-and-Drop: auto-detects build by archive name and accepts paired ZIP + checksum files."
            "Smart unwrap extraction (avoids duplicate nested folders) + pre-extraction script security audit."
            "Added SHA256SUMS.txt generator, remote URL checksum verification, launcher auto-launch prompt, and sound notifications."
        )}
        @{ Ver = "1.7.0 — 1.8.4"; Notes = @(
            "Folder preset picker for Favorite Folder, clipboard SHA-256 verification, CSV log export, and Desktop shortcut creator."
            "Automatic startup preloading of settings, custom builds, and JSON log entries."
        )}
        @{ Ver = "1.5.0 — 1.6.0"; Notes = @(
            "Core SHA-256 verification engine, built-in presets (Tequila, VODKA Continued, VODKA, LarpMoreBetter)."
            "Custom builds JSON storage, Quiet Mode, bilingual EN/RU interface, and JSON verification logging."
        )}
    )

    foreach ($v in $versions) {
        Write-Line "  ★ $($v.Ver)" $pColor
        foreach ($n in $v.Notes) {
            Write-Line "    • $n" Gray
        }
        Write-Host ""
    }

    Read-Host "  $(T 'PressEnter')"
}
