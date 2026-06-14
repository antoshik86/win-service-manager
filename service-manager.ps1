#requires -RunAsAdministrator

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# ═══════════════════════════════════════════════════════════════════
# i18n
# ═══════════════════════════════════════════════════════════════════
$script:i18n = @{
    'en' = @{
        'app_title'       = 'Windows Service Manager'
        'search'          = 'Search...'
        'category_all'    = 'All'
        'status_running'  = 'Running'
        'status_stopped'  = 'Stopped'
        'start_auto'      = 'Automatic'
        'start_auto_delay'= 'Auto (Delayed)'
        'start_manual'    = 'Manual'
        'start_disabled'  = 'Disabled'
        'test_panel_msg'  = '⚠ {0}: {1} disabled. {2}:{3:D2} remaining'
        'test_btn_ok'     = '✓ All good'
        'test_btn_undo'   = '↩ Rollback'
        'optimize_title'  = 'Services to Optimize'
        'optimize_desc'   = 'Services not run in 90+ days'
        'btn_disable'     = 'Disable All'
        'btn_test_all'    = 'Test All'
        'maxenable_confirm' = 'This will enable ALL services ({0} services). Are you sure?'
        'preset_apply_confirm' = 'This preset will change {0} services. Apply?'
        'preset_save'     = 'Save as Preset...'
        'preset_import'   = 'Import Preset...'
        'preset_export'   = 'Export Preset...'
        'error_admin'     = 'Run as Administrator!'
        'error_admin_msg' = 'This tool must be run as Administrator to manage services.'
        'err_fail_start'  = 'Failed to start:'
        'err_fail_stop'   = 'Failed to stop:'
        'err_fail_change' = 'Failed to change start type:'
        'label_category'  = 'Category'
        'label_starttype' = 'Start Type'
        'label_risk'      = 'Risk'
        'label_ram'       = 'RAM'
        'label_breaks'    = 'If disabled'
        'no_selection'    = 'Select a service to see details'
        'enable_all'      = 'Enabling services...'
        'all_enabled'     = 'All services enabled.'
        'no_candidates'   = 'No optimization candidates found.'
        'test_in_progress'= 'Test already in progress for {0}'
        'confirm_stop'    = 'Stop {0}?'
        'apply_mode_q'   = 'Apply with Test Mode? Yes=Test, No=Immediate, Cancel=Abort'
        'rollback_fail'   = 'Rollback failed for {0}: {1}'
        'lang_changed'    = 'Language changed. Restart the app for full effect.'
        'preset_name'     = 'Preset name:'
    }
    'ru' = @{
        'app_title'       = 'Диспетчер служб Windows'
        'search'          = 'Поиск...'
        'category_all'    = 'Все'
        'status_running'  = 'Работает'
        'status_stopped'  = 'Остановлена'
        'start_auto'      = 'Авто'
        'start_auto_delay'= 'Авто (отлож.)'
        'start_manual'    = 'Вручную'
        'start_disabled'  = 'Отключена'
        'test_panel_msg'  = '⚠ {0}: {1} откл. Осталось {2}:{3:D2}'
        'test_btn_ok'     = '✓ Всё норм'
        'test_btn_undo'   = '↩ Откат'
        'optimize_title'  = 'Службы для оптимизации'
        'optimize_desc'   = 'Не запускались 90+ дней'
        'btn_disable'     = 'Откл все'
        'btn_test_all'    = 'Тест все'
        'maxenable_confirm' = 'Включить ВСЕ службы ({0} служб)?'
        'preset_apply_confirm' = 'Пресет изменит {0} служб. Применить?'
        'preset_save'     = 'Сохранить пресет...'
        'preset_import'   = 'Импорт пресета...'
        'preset_export'   = 'Экспорт пресета...'
        'error_admin'     = 'Запустите от имени Администратора!'
        'error_admin_msg' = 'Эта программа должна быть запущена от имени Администратора.'
        'err_fail_start'  = 'Ошибка пуска:'
        'err_fail_stop'   = 'Ошибка останова:'
        'err_fail_change' = 'Ошибка смены типа:'
        'label_category'  = 'Категория'
        'label_starttype' = 'Тип запуска'
        'label_risk'      = 'Риск'
        'label_ram'       = 'Память'
        'label_breaks'    = 'Если отключить'
        'no_selection'    = 'Выберите службу для просмотра'
        'enable_all'      = 'Включение служб...'
        'all_enabled'     = 'Все службы включены.'
        'no_candidates'   = 'Кандидатов для оптимизации нет.'
        'test_in_progress'= 'Тест уже запущен для {0}'
        'confirm_stop'    = 'Остановить {0}?'
        'apply_mode_q'   = 'Применить с тестовым режимом? Да=Тест, Нет=Сразу, Отмена=Отказ'
        'rollback_fail'   = 'Ошибка отката {0}: {1}'
        'lang_changed'    = 'Язык изменён. Перезапустите приложение для полного эффекта.'
        'preset_name'     = 'Имя пресета:'
    }
}

$script:i18n_extra = @{}
$script:current_lang = if ([System.Globalization.CultureInfo]::CurrentUICulture.Name -like 'ru*') { 'ru' } else { 'en' }

function tr($key) {
    $lang = $script:current_lang
    if ($script:i18n_extra.ContainsKey($lang) -and $script:i18n_extra[$lang].ContainsKey($key)) {
        return $script:i18n_extra[$lang][$key]
    }
    if ($script:i18n[$lang].ContainsKey($key)) {
        return $script:i18n[$lang][$key]
    }
    if ($script:i18n['en'].ContainsKey($key)) {
        return $script:i18n['en'][$key]
    }
    return $key
}

$tr = $script:i18n[$script:current_lang]

$langDir = Join-Path (Split-Path -Parent $PSCommandPath) 'lang'
if (Test-Path $langDir) {
    Get-ChildItem $langDir -Filter '*.ps1' | ForEach-Object {
        try { . $_.FullName } catch {}
    }
}

# ═══════════════════════════════════════════════════════════════════
# Data Storage
# ═══════════════════════════════════════════════════════════════════
$script:DataDir = Split-Path -Parent $PSCommandPath
$script:JsonPath = Join-Path $script:DataDir 'service-history.json'
$script:RegPath = 'HKCU:\Software\ServiceTracker'

function Get-StoredData {
    $data = @{ history = @{}; testPending = @{}; settings = @{}; userPresets = @{} }
    if (Test-Path $script:JsonPath) {
        try { $data = Get-Content $script:JsonPath -Raw -Encoding UTF8 | ConvertFrom-Json -AsHashtable } catch {
            try { Copy-Item $script:JsonPath "$script:JsonPath.bak" -Force } catch {}
        }
    }
    return $data
}

function Save-StoredData($data) {
    $json = $data | ConvertTo-Json -Depth 10
    $json | Out-File $script:JsonPath -Encoding UTF8 -Force
    if ($data.testPending.Count -gt 0) {
        if (-not (Test-Path $script:RegPath)) { New-Item -Path $script:RegPath -Force | Out-Null }
        foreach ($svc in $data.testPending.Keys) {
            $p = "$script:RegPath\TestPending\$svc"
            if (-not (Test-Path $p)) { New-Item -Path $p -Force | Out-Null }
            Set-ItemProperty -Path $p -Name 'OriginalStartType' -Value $data.testPending[$svc].OriginalStartType -Force
            Set-ItemProperty -Path $p -Name 'ExpiryISO' -Value $data.testPending[$svc].ExpiryISO -Force
            Set-ItemProperty -Path $p -Name 'WasRunning' -Value $data.testPending[$svc].WasRunning -Force
        }
    }
}

$script:storedData = Get-StoredData

# ═══════════════════════════════════════════════════════════════════
# Service Descriptions
# ═══════════════════════════════════════════════════════════════════
$script:ServiceDescriptions = @{
    'Dhcp' = @{ category='Network'; risk='Critical'; ram='<10 MB'; desc_en='Registers and updates IP addresses and DNS records. Without this service, the computer cannot obtain an IP address automatically.'; desc_ru='Регистрирует и обновляет IP-адреса и DNS-записи. Без этой службы компьютер не может получить IP-адрес автоматически.'; breaks_en='No internet access. No network connectivity.'; breaks_ru='Нет доступа к интернету. Нет сетевого подключения.' }
    'Dnscache' = @{ category='Network'; risk='Moderate'; ram='<5 MB'; desc_en='Caches DNS lookups to speed up website access. Disabling causes slower browsing but does not break connectivity.'; desc_ru='Кеширует DNS-запросы для ускорения загрузки сайтов. Отключение замедляет браузинг, но не ломает подключение.'; breaks_en='Websites load slower. No internet impact otherwise.'; breaks_ru='Сайты загружаются медленнее. В остальном интернет работает.' }
    'WlanSvc' = @{ category='Network'; risk='Critical'; ram='<15 MB'; desc_en='Manages wireless network connections. Required for Wi-Fi to function.'; desc_ru='Управляет беспроводными сетевыми подключениями. Требуется для работы Wi-Fi.'; breaks_en='No Wi-Fi. Ethernet still works.'; breaks_ru='Не работает Wi-Fi. Ethernet работает.' }
    'Audiosrv' = @{ category='Audio'; risk='Critical'; ram='<15 MB'; desc_en='Manages audio devices and sound. Without it, no sound output or input.'; desc_ru='Управляет звуковыми устройствами. Без неё нет звука.'; breaks_en='No sound. No microphone. All audio-related apps fail.'; breaks_ru='Нет звука. Не работает микрофон. Все аудио-приложения не работают.' }
    'AudioEndpointBuilder' = @{ category='Audio'; risk='Critical'; ram='<5 MB'; desc_en='Builds audio device endpoints. Required for Audiosrv to detect audio devices.'; desc_ru='Строит конечные точки аудиоустройств. Требуется для обнаружения аудиоустройств.'; breaks_en='Audio devices not detected. No sound.'; breaks_ru='Аудиоустройства не обнаруживаются. Нет звука.' }
    'Themes' = @{ category='System'; risk='Safe'; ram='<30 MB'; desc_en='Manages visual themes. Disabling switches to classic Windows look and frees ~30 MB RAM.'; desc_ru='Управляет визуальными темами. Отключение переключает на классический вид Windows и освобождает ~30 МБ RAM.'; breaks_en='Classic Windows appearance. Aero/transparency disabled.'; breaks_ru='Классический вид Windows. Aero/прозрачность отключены.' }
    'SysMain' = @{ category='System'; risk='Safe'; ram='<200 MB'; desc_en='Superfetch / Prefetch. Preloads frequently used apps into RAM. On SSDs, benefit is minimal.'; desc_ru='Superfetch / Prefetch. Предзагружает часто используемые приложения в RAM. На SSD польза минимальна.'; breaks_en='Apps may take slightly longer to start. Frees ~200 MB RAM.'; breaks_ru='Приложения могут запускаться чуть дольше. Освобождает ~200 МБ RAM.' }
    'BFE' = @{ category='Security'; risk='Critical'; ram='<10 MB'; desc_en='Base Filtering Engine. Required for Windows Firewall, IPsec, and Windows Filtering Platform.'; desc_ru='Базовая фильтрация. Требуется для брандмауэра, IPsec и платформы фильтрации Windows.'; breaks_en='Firewall stops working. IPsec fails. Security compromised.'; breaks_ru='Брандмауэр не работает. IPsec не работает. Безопасность под угрозой.' }
    'mpssvc' = @{ category='Security'; risk='Moderate'; ram='<15 MB'; desc_en='Windows Defender Firewall. Blocks unauthorized network traffic.'; desc_ru='Брандмауэр Защитника Windows. Блокирует неавторизованный трафик.'; breaks_en='Firewall disabled. System exposed to network threats.'; breaks_ru='Брандмауэр отключен. Система уязвима для сетевых угроз.' }
    'wscsvc' = @{ category='Security'; risk='Safe'; ram='<5 MB'; desc_en='Security Center. Reports security status (antivirus, firewall, updates). Informational only.'; desc_ru='Центр безопасности. Показывает статус антивируса, брандмауэра, обновлений. Информационная служба.'; breaks_en='Security notifications disappear. Security status unknown.'; breaks_ru='Пропадают уведомления безопасности. Статус неизвестен.' }
    'Spooler' = @{ category='System'; risk='Moderate'; ram='<15 MB'; desc_en='Print Spooler. Manages print jobs and queues. Required for printing.'; desc_ru='Диспетчер печати. Управляет очередью печати. Требуется для печати.'; breaks_en='Cannot print. No print queue. Fax and scan may also fail.'; breaks_ru='Невозможно печатать. Нет очереди печати. Факс и сканер также могут не работать.' }
    'EventLog' = @{ category='System'; risk='Moderate'; ram='<10 MB'; desc_en='Windows Event Log. Logs system, application, and security events. Required for troubleshooting.'; desc_ru='Журнал событий Windows. Логирует системные, прикладные события и события безопасности. Требуется для диагностики.'; breaks_en='Event Viewer empty. Many apps and services fail to start (dependency chain).'; breaks_ru='Просмотр событий пуст. Многие приложения и службы не запускаются (цепочка зависимостей).' }
    'CryptSvc' = @{ category='Security'; risk='Critical'; ram='<10 MB'; desc_en='Cryptographic Services. Manages certificates, encryption, and Windows Update signature verification.'; desc_ru='Службы криптографии. Управляет сертификатами, шифрованием и проверкой подписей обновлений.'; breaks_en='Windows Update fails. Certificate validation fails. Some apps cannot verify signatures.'; breaks_ru='Обновления Windows не устанавливаются. Валидация сертификатов не работает.' }
    'gpsvc' = @{ category='System'; risk='Moderate'; ram='<10 MB'; desc_en='Group Policy Client. Applies Group Policy settings configured by administrators.'; desc_ru='Клиент групповой политики. Применяет настройки групповой политики.'; breaks_en='Group Policy settings not applied. Domain-joined computers may have issues.'; breaks_ru='Настройки групповой политики не применяются. Проблемы на доменных ПК.' }
    'PlugPlay' = @{ category='System'; risk='Critical'; ram='<5 MB'; desc_en='Plug and Play. Detects and configures hardware automatically (USB, monitors, keyboards, mice).'; desc_ru='Plug and Play. Автоматически обнаруживает и настраивает оборудование (USB, мониторы, клавиатуры, мыши).'; breaks_en='New hardware not detected. USB devices, monitors, input devices stop working.'; breaks_ru='Новое оборудование не обнаруживается. USB, мониторы, устройства ввода не работают.' }
    'Power' = @{ category='System'; risk='Moderate'; ram='<5 MB'; desc_en='Power Management. Manages power policies, sleep, hibernate, and battery settings.'; desc_ru='Питание. Управляет политиками питания, сном, гибернацией и настройками батареи.'; breaks_en='Sleep/hibernate broken. Power plan changes not applied. On laptops: battery may drain faster.'; breaks_ru='Сон/гибернация сломаны. Изменения схемы питания не применяются. На ноутбуках: ускоренный разряд.' }
    'ProfSvc' = @{ category='System'; risk='Critical'; ram='<10 MB'; desc_en='User Profile Service. Manages loading and unloading of user profiles during login/logoff.'; desc_ru='Служба профилей пользователей. Загружает и выгружает профили при входе/выходе.'; breaks_en='Cannot log in. User profiles fail to load.'; breaks_ru='Невозможно войти. Профили пользователей не загружаются.' }
    'SamSs' = @{ category='Security'; risk='Critical'; ram='<5 MB'; desc_en='Security Accounts Manager. Manages the SAM database of local user accounts and passwords.'; desc_ru='Диспетчер учетных записей безопасности. Управляет базой SAM локальных пользователей и паролей.'; breaks_en='Cannot log in. Account authentication fails completely.'; breaks_ru='Невозможно войти. Аутентификация полностью не работает.' }
    'Schedule' = @{ category='System'; risk='Moderate'; ram='<10 MB'; desc_en='Task Scheduler. Runs scheduled tasks. Required for many system maintenance tasks.'; desc_ru='Планировщик заданий. Запускает запланированные задачи. Требуется для многих задач обслуживания системы.'; breaks_en='Scheduled tasks stop working. Automatic maintenance, defrag, updates may fail.'; breaks_ru='Запланированные задачи не работают. Автообслуживание, дефрагментация, обновления могут не запускаться.' }
    'WpnService' = @{ category='System'; risk='Safe'; ram='<15 MB'; desc_en='Windows Push Notifications. Delivers toast notifications from apps and system.'; desc_ru='Система push-уведомлений Windows. Доставляет всплывающие уведомления от приложений и системы.'; breaks_en='No toast notifications. Tile updates stop working.'; breaks_ru='Нет всплывающих уведомлений. Обновления плиток не работают.' }
    'UsoSvc' = @{ category='System'; risk='Moderate'; ram='<15 MB'; desc_en='Update Orchestrator. Manages Windows Update download and installation process.'; desc_ru='Оркестратор обновлений. Управляет загрузкой и установкой обновлений Windows.'; breaks_en='Windows Update fails. No automatic updates.'; breaks_ru='Обновления Windows не работают. Нет автоматических обновлений.' }
    'DoSvc' = @{ category='System'; risk='Safe'; ram='<10 MB'; desc_en='Delivery Optimization. P2P update sharing between PCs on local network. Safe to disable.'; desc_ru='Оптимизация доставки. P2P-обмен обновлениями между ПК в локальной сети. Безопасно отключать.'; breaks_en='Updates downloaded from Microsoft directly instead of LAN peers. No functional impact.'; breaks_ru='Обновления загружаются напрямую от Microsoft вместо LAN-пиров. Без последствий.' }
    'LanmanServer' = @{ category='Network'; risk='Moderate'; ram='<15 MB'; desc_en='Server service. Allows this computer to share files, folders, and printers over the network.'; desc_ru='Сервер. Позволяет этому компьютеру делиться файлами, папками и принтерами по сети.'; breaks_en='Computer invisible on network. No file/printer sharing. Still can access the internet.'; breaks_ru='Компьютер не виден в сети. Нет общего доступа к файлам/принтерам. Интернет работает.' }
    'LanmanWorkstation' = @{ category='Network'; risk='Moderate'; ram='<10 MB'; desc_en='Workstation service. Allows access to shared files and printers on other network computers.'; desc_ru='Рабочая станция. Позволяет получать доступ к общим файлам и принтерам на других компьютерах сети.'; breaks_en='Cannot access network shares. Cannot map network drives. Internet still works.'; breaks_ru='Нет доступа к сетевым папкам. Нельзя подключить сетевой диск. Интернет работает.' }
    'NlaSvc' = @{ category='Network'; risk='Moderate'; ram='<5 MB'; desc_en='Network Location Awareness. Determines network type (domain/private/public) and connectivity status.'; desc_ru='Сведения о подключенных сетях. Определяет тип сети (домен/частная/публичная) и статус подключения.'; breaks_en='Network type incorrectly detected. Some firewall rules may not apply correctly.'; breaks_ru='Тип сети определяется неправильно. Некоторые правила брандмауэра могут не применяться.' }
    'RmSvc' = @{ category='Network'; risk='Safe'; ram='<5 MB'; desc_en='Radio Management Service. Controls airplane mode and wireless radio toggles (WiFi, Bluetooth).'; desc_ru='Служба управления радио. Управляет авиарежимом и переключателями беспроводных радио (WiFi, Bluetooth).'; breaks_en='Airplane mode button may not work. WiFi/BT radios still function normally.'; breaks_ru='Кнопка авиарежима может не работать. WiFi/BT продолжают работать.' }
    'FontCache' = @{ category='System'; risk='Moderate'; ram='<20 MB'; desc_en='Windows Font Cache. Caches font data for faster rendering. Without it, fonts load slower.'; desc_ru='Кэш шрифтов Windows. Кеширует данные шрифтов для ускорения отрисовки. Без неё шрифты загружаются медленнее.'; breaks_en='Text rendering noticeably slower. Fonts may glitch in some apps.'; breaks_ru='Отрисовка текста заметно медленнее. В некоторых приложениях возможны глюки со шрифтами.' }
    'stisvc' = @{ category='System'; risk='Safe'; ram='<10 MB'; desc_en='Windows Image Acquisition. Manages scanners, cameras, and other imaging devices.'; desc_ru='Служба загрузки изображений Windows (WIA). Управляет сканерами, камерами и другими устройствами захвата изображений.'; breaks_en='Scanners and cameras not detected by imaging apps.'; breaks_ru='Сканеры и камеры не обнаруживаются приложениями для работы с изображениями.' }
    'BITS' = @{ category='Network'; risk='Moderate'; ram='<10 MB'; desc_en='Background Intelligent Transfer Service. Transfers files in the background using idle bandwidth. Used by Windows Update, Microsoft Store.'; desc_ru='Фоновая интеллектуальная служба передачи (BITS). Передаёт файлы в фоне, используя незанятую полосу. Используется Windows Update, Microsoft Store.'; breaks_en='Windows Update may not download. Microsoft Store may fail.'; breaks_ru='Windows Update может не загружать обновления. Microsoft Store может не работать.' }
    'iphlpsvc' = @{ category='Network'; risk='Safe'; ram='<10 MB'; desc_en='IP Helper. Enables IPv6 transition technologies (Teredo, 6to4, ISATAP). Not needed for most home networks.'; desc_ru='Вспомогательная служба IP. Включает технологии перехода на IPv6 (Teredo, 6to4, ISATAP). Не нужна для большинства домашних сетей.'; breaks_en='Teredo/6to4 stop working. No impact for typical IPv4 or native IPv6 connections.'; breaks_ru='Teredo/6to4 не работают. Без последствий для типичных IPv4 или нативных IPv6 подключений.' }
    'RasMan' = @{ category='Network'; risk='Moderate'; ram='<10 MB'; desc_en='Remote Access Connection Manager. Manages VPN and dial-up connections. Needed if you use VPN.'; desc_ru='Диспетчер подключений удаленного доступа. Управляет VPN и дозвоном. Нужен, если вы используете VPN.'; breaks_en='VPN connections fail. Dial-up fails. Built-in Windows VPN will not work.'; breaks_ru='VPN-подключения не работают. Дозвон не работает. Встроенный VPN Windows не работает.' }
    'SstpSvc' = @{ category='Network'; risk='Safe'; ram='<5 MB'; desc_en='Secure Socket Tunneling Protocol Service. Supports SSTP VPN protocol. Only needed for SSTP VPNs.'; desc_ru='Служба SSTP. Поддерживает протокол SSTP VPN. Нужна только для SSTP VPN.'; breaks_en='SSTP VPN does not work. Other VPN protocols (L2TP, IKEv2, PPTP) still work.'; breaks_ru='SSTP VPN не работает. Другие протоколы VPN (L2TP, IKEv2, PPTP) работают.' }
    'SessionEnv' = @{ category='System'; risk='Safe'; ram='<5 MB'; desc_en='Remote Desktop Session Environment. Configures remote desktop sessions. Not needed unless hosting RDP.'; desc_ru='Настройка сервера удаленных рабочих столов. Настраивает сеансы удаленного рабочего стола. Не нужна, если вы не хостите RDP.'; breaks_en='Remote Desktop hosting broken. RDP client still works for connecting out.'; breaks_ru='Хостинг удаленного рабочего стола сломан. RDP-клиент для подключений наружу работает.' }
    'TermService' = @{ category='System'; risk='Safe'; ram='<5 MB'; desc_en='Remote Desktop Services. Allows remote desktop hosting. Safe to disable if you do not host RDP.'; desc_ru='Службы удаленных рабочих столов. Позволяет хостить удаленный рабочий стол. Безопасно отключать, если вы не хостите RDP.'; breaks_en='Cannot host Remote Desktop sessions. RDP client still works for connecting out.'; breaks_ru='Нельзя принимать RDP-подключения. RDP-клиент для подключений наружу работает.' }
    'UmRdpService' = @{ category='System'; risk='Safe'; ram='<5 MB'; desc_en='Remote Desktop Port Redirector. Redirects ports/devices in RDP sessions. Not needed if RDP is off.'; desc_ru='Перенаправитель портов служб удаленных рабочих столов. Перенаправляет порты/устройства в RDP-сеансах. Не нужен, если RDP отключен.'; breaks_en='Redirected drives/printers in RDP sessions may not work.'; breaks_ru='Перенаправленные диски/принтеры в RDP-сеансах могут не работать.' }
    'CertPropSvc' = @{ category='Security'; risk='Safe'; ram='<5 MB'; desc_en='Certificate Propagation. Copies smart card certificates. Only needed for smart card logon.'; desc_ru='Распространение сертификата. Копирует сертификаты смарт-карт. Нужна только для входа по смарт-карте.'; breaks_en='Smart card logon may not work.'; breaks_ru='Вход по смарт-карте может не работать.' }
    'KeyIso' = @{ category='Security'; risk='Critical'; ram='<5 MB'; desc_en='CNG Key Isolation. Protects cryptographic keys from unauthorized access. Required for BitLocker, EFS, TPM.'; desc_ru='Изоляция ключей CNG. Защищает криптографические ключи от несанкционированного доступа. Требуется для BitLocker, EFS, TPM.'; breaks_en='BitLocker fails. Encrypted files (EFS) inaccessible. TPM functions break.'; breaks_ru='BitLocker не работает. Зашифрованные файлы (EFS) недоступны. Функции TPM сломаны.' }
    'DcomLaunch' = @{ category='System'; risk='Critical'; ram='<5 MB'; desc_en='DCOM Server Process Launcher. Launches COM and DCOM services. Critical system service.'; desc_ru='Модуль запуска процессов DCOM-сервера. Запускает COM и DCOM службы. Критическая системная служба.'; breaks_en='System instability. Many Windows components fail. RpcSs also affected.'; breaks_ru='Нестабильность системы. Множество компонентов Windows не работают. RpcSs также затронут.' }
    'RpcSs' = @{ category='System'; risk='Critical'; ram='<10 MB'; desc_en='Remote Procedure Call (RPC). The fundamental IPC mechanism of Windows. Almost everything depends on it.'; desc_ru='Удаленный вызов процедур (RPC). Фундаментальный механизм межпроцессного взаимодействия Windows. От него зависит почти всё.'; breaks_en='Complete system failure. Windows will not function. Cannot disable safely.'; breaks_ru='Полный отказ системы. Windows не работает. Нельзя отключить.' }
    'RpcEptMapper' = @{ category='System'; risk='Critical'; ram='<5 MB'; desc_en='RPC Endpoint Mapper. Maps RPC service identifiers to endpoints. Required for RPC to work.'; desc_ru='Сопоставитель конечных точек RPC. Сопоставляет идентификаторы служб RPC с конечными точками. Требуется для работы RPC.'; breaks_en='RPC communication breaks. Many services fail to start.'; breaks_ru='RPC-коммуникация сломана. Многие службы не запускаются.' }
    'DPS' = @{ category='System'; risk='Safe'; ram='<10 MB'; desc_en='Diagnostic Policy Service. Detects and troubleshoots Windows problems (network, performance, hardware).'; desc_ru='Служба политики диагностики. Обнаруживает и устраняет неполадки Windows (сеть, производительность, оборудование).'; breaks_en='Windows troubleshooters stop working. Problem reports not generated.'; breaks_ru='Средства устранения неполадок Windows не работают. Отчеты о проблемах не создаются.' }
    'FDResPub' = @{ category='Network'; risk='Safe'; ram='<5 MB'; desc_en='Function Discovery Resource Publication. Publishes this computer to the network for discovery. Used for media streaming and file sharing discovery.'; desc_ru='Публикация ресурсов обнаружения функции. Публикует этот компьютер в сети для обнаружения. Используется для обнаружения медиа-стриминга и общих папок.'; breaks_en='Computer less discoverable on network. Network discovery may not work.'; breaks_ru='Компьютер менее заметен в сети. Сетевое обнаружение может не работать.' }
    'fdPHost' = @{ category='Network'; risk='Safe'; ram='<5 MB'; desc_en='Function Discovery Provider Host. Hosts function discovery providers for network device discovery.'; desc_ru='Хост поставщика функции обнаружения. Размещает поставщиков обнаружения функций для поиска сетевых устройств.'; breaks_en='Network discovery less reliable. Minor impact.'; breaks_ru='Сетевое обнаружение менее надежно. Незначительное влияние.' }
    'TabletInputService' = @{ category='System'; risk='Safe'; ram='<15 MB'; desc_en='Touch Keyboard and Handwriting Panel. Provides on-screen keyboard and handwriting for touch/pen input.'; desc_ru='Сенсорная клавиатура и панель рукописного ввода. Экранная клавиатура и рукописный ввод для касания/пера.'; breaks_en='Touch keyboard not available. Handwriting input not available.'; breaks_ru='Сенсорная клавиатура недоступна. Рукописный ввод недоступен.' }
    'W32Time' = @{ category='System'; risk='Moderate'; ram='<5 MB'; desc_en='Windows Time Service. Synchronizes system clock with time servers. Prevents clock drift.'; desc_ru='Служба времени Windows. Синхронизирует системные часы с серверами времени. Предотвращает уход часов.'; breaks_en='System clock may drift over time. Time sync fails.'; breaks_ru='Системные часы могут начать отставать/спешить. Синхронизация времени не работает.' }
    'Winmgmt' = @{ category='System'; risk='Moderate'; ram='<15 MB'; desc_en='Windows Management Instrumentation (WMI). Provides management data and operations. Many third-party apps use WMI.'; desc_ru='Инструментарий управления Windows (WMI). Предоставляет данные и операции управления. Многие сторонние приложения используют WMI.'; breaks_en='WMI-dependent apps and scripts fail. System management tools fail.'; breaks_ru='Приложения и скрипты, зависящие от WMI, не работают. Инструменты управления системой не работают.' }
    'Wcmsvc' = @{ category='Network'; risk='Critical'; ram='<10 MB'; desc_en='Windows Connection Manager. Manages network connectivity decisions. Required for automatic network switching.'; desc_ru='Диспетчер подключений Windows. Управляет решениями о сетевом подключении. Требуется для автоматического переключения сетей.'; breaks_en='Network connectivity management breaks. Auto-switching between WiFi/Ethernet fails.'; breaks_ru='Управление сетевыми подключениями сломано. Авто-переключение между WiFi/Ethernet не работает.' }
    'nsi' = @{ category='Network'; risk='Critical'; ram='<5 MB'; desc_en='Network Store Interface Service. Stores network interface information. Required for network connectivity.'; desc_ru='Служба интерфейса сохранения сети. Хранит информацию о сетевых интерфейсах. Требуется для работы сети.'; breaks_en='Network configuration breaks. No connectivity.'; breaks_ru='Конфигурация сети сломана. Нет подключения.' }
    'PolicyAgent' = @{ category='Security'; risk='Safe'; ram='<10 MB'; desc_en='IPsec Policy Agent. Manages IPsec policies. Only needed if using IPsec for network security.'; desc_ru='Агент политики IPsec. Управляет политиками IPsec. Нужен только при использовании IPsec для безопасности сети.'; breaks_en='IPsec policies not applied. No impact in typical home networks.'; breaks_ru='Политики IPsec не применяются. Без последствий в типичных домашних сетях.' }
    'BrokerInfrastructure' = @{ category='System'; risk='Critical'; ram='<10 MB'; desc_en='Background Tasks Infrastructure. Manages background tasks for UWP/Modern apps. Critical for modern Windows.'; desc_ru='Служба инфраструктуры фоновых задач. Управляет фоновыми задачами для UWP/Modern приложений. Критична для современного Windows.'; breaks_en='Start menu, Action Center, and many UWP apps break. System instability.'; breaks_ru='Меню Пуск, Центр уведомлений и многие UWP-приложения сломаны. Нестабильность системы.' }
    'SystemEventsBroker' = @{ category='System'; risk='Critical'; ram='<10 MB'; desc_en='System Events Broker. Coordinates background work for UWP apps. Works alongside BrokerInfrastructure.'; desc_ru='Брокер системных событий. Координирует фоновую работу UWP-приложений. Работает вместе с BrokerInfrastructure.'; breaks_en='Background app tasks fail. Modern app functionality breaks.'; breaks_ru='Фоновые задачи приложений не работают. Функциональность Modern приложений сломана.' }
    'CDPSvc' = @{ category='System'; risk='Moderate'; ram='<10 MB'; desc_en='Connected Devices Platform. Manages connected device roaming and sync (cross-device experiences).'; desc_ru='Служба платформы подключенных устройств. Управляет роумингом и синхронизацией между устройствами.'; breaks_en='Cross-device features break. "Your Phone" and similar features fail.'; breaks_ru='Кросс-девайс функции не работают. "Ваш телефон" и подобные функции сломаны.' }
    'UserManager' = @{ category='System'; risk='Critical'; ram='<10 MB'; desc_en='User Manager. Manages user account and group membership changes. Required for user operations.'; desc_ru='Диспетчер пользователей. Управляет изменениями учетных записей и членством в группах. Требуется для операций с пользователями.'; breaks_en='User account management fails. Cannot add/remove users.'; breaks_ru='Управление учетными записями не работает. Нельзя добавить/удалить пользователей.' }
    'StateRepository' = @{ category='System'; risk='Critical'; ram='<30 MB'; desc_en='State Repository Service. Provides structured storage for app state. Used by Windows apps.'; desc_ru='Служба репозитория состояний. Предоставляет структурированное хранение для состояния приложений. Используется приложениями Windows.'; breaks_en='Start menu, File Explorer search, and apps using state may break.'; breaks_ru='Меню Пуск, поиск в Проводнике и приложения, использующие состояние, могут не работать.' }
    'StorSvc' = @{ category='System'; risk='Moderate'; ram='<10 MB'; desc_en='Storage Service. Manages storage settings and provides storage-related APIs for apps.'; desc_ru='Служба хранилища. Управляет настройками хранилища и предоставляет API для работы с хранилищем приложениям.'; breaks_en='Storage Sense fails. Some Windows apps may not detect storage properly.'; breaks_ru='Контроль памяти не работает. Некоторые приложения Windows могут неправильно определять хранилище.' }
    'ClickToRunSvc' = @{ category='3rd-Party'; risk='Moderate'; ram='<50 MB'; desc_en='Microsoft Office Click-to-Run Service. Manages Office installation, updates, and licensing. Required for modern Office.'; desc_ru='Служба Microsoft Office Click-to-Run. Управляет установкой, обновлениями и лицензированием Office. Требуется для современного Office.'; breaks_en='Microsoft Office (365/2021/2019) will not start or fails to activate.'; breaks_ru='Microsoft Office (365/2021/2019) не запускается или не активируется.' }
    'hidserv' = @{ category='System'; risk='Moderate'; ram='<5 MB'; desc_en='Human Interface Device Service. Manages HID devices (keyboards, mice, game controllers, touchscreens).'; desc_ru='Доступ к HID-устройствам. Управляет HID-устройствами (клавиатуры, мыши, геймпады, сенсорные экраны).'; breaks_en='Special keyboard/mouse keys may stop working. Game controllers may not be detected.'; breaks_ru='Специальные клавиши клавиатуры/мыши могут не работать. Геймпады могут не обнаруживаться.' }
    'BthAvctpSvc' = @{ category='Bluetooth'; risk='Moderate'; ram='<5 MB'; desc_en='AVCTP service. Audio/Video Control Transport Protocol for Bluetooth remote control.'; desc_ru='Служба AVCTP. Протокол управления аудио/видео для Bluetooth-пультов.'; breaks_en='Bluetooth remote control (play/pause/volume from BT device) stops working.'; breaks_ru='BT-пульты (play/pause/громкость с BT-устройства) не работают.' }
    'bthserv' = @{ category='Bluetooth'; risk='Moderate'; ram='<5 MB'; desc_en='Bluetooth Support Service. Core Bluetooth service. Required for all Bluetooth functionality.'; desc_ru='Служба поддержки Bluetooth. Основная служба Bluetooth. Требуется для всего Bluetooth.'; breaks_en='No Bluetooth. All BT devices (headsets, mice, keyboards) stop working.'; breaks_ru='Bluetooth не работает. Все BT-устройства (гарнитуры, мыши, клавиатуры) не работают.' }
    'BTAGService' = @{ category='Bluetooth'; risk='Safe'; ram='<5 MB'; desc_en='Bluetooth Audio Gateway Service. Supports Bluetooth hands-free and audio devices.'; desc_ru='Служба звукового шлюза Bluetooth. Поддерживает Bluetooth-гарнитуры и аудиоустройства.'; breaks_en='Bluetooth audio devices (headsets, speakers) limited functionality.'; breaks_ru='Bluetooth-аудиоустройства (гарнитуры, колонки) с ограниченной функциональностью.' }
    'Netman' = @{ category='Network'; risk='Safe'; ram='<5 MB'; desc_en='Network Connections. Manages the Network and Dial-up Connections folder. Displays network status.'; desc_ru='Сетевые подключения. Управляет папкой "Сетевые подключения и дозвон". Отображает статус сети.'; breaks_en='Network Connections folder in Control Panel may not show correctly.'; breaks_ru='Папка "Сетевые подключения" в Панели управления может не отображаться корректно.' }
    'netprofm' = @{ category='Network'; risk='Safe'; ram='<5 MB'; desc_en='Network List Service. Identifies networks the computer has connected to and provides their properties.'; desc_ru='Служба списка сетей. Определяет сети, к которым подключался компьютер, и предоставляет их свойства.'; breaks_en='Network list empty. Network profile switching may not work.'; breaks_ru='Список сетей пуст. Переключение между сетевыми профилями может не работать.' }
    'SSDPSRV' = @{ category='Network'; risk='Safe'; ram='<5 MB'; desc_en='SSDP Discovery. Discovers network devices using SSDP protocol (UPnP devices).'; desc_ru='Обнаружение SSDP. Обнаруживает сетевые устройства по протоколу SSDP (UPnP-устройства).'; breaks_en='UPnP devices not automatically detected. Routers/media servers may not auto-discover.'; breaks_ru='UPnP-устройства не обнаруживаются автоматически. Роутеры/медиа-серверы могут не обнаруживаться.' }
    'Camsvc' = @{ category='System'; risk='Moderate'; ram='<5 MB'; desc_en='Capability Access Manager Service. Manages app permissions (camera, microphone, location, etc.) in Windows settings.'; desc_ru='Служба диспетчера доступа к возможностям. Управляет разрешениями приложений (камера, микрофон, местоположение и т.д.) в настройках Windows.'; breaks_en='App permission settings may not apply correctly.'; breaks_ru='Настройки разрешений приложений могут не применяться корректно.' }
    'TokenBroker' = @{ category='System'; risk='Moderate'; ram='<5 MB'; desc_en='Web Account and Token Broker. Manages authentication tokens for Microsoft accounts and web accounts.'; desc_ru='Диспетчер учетных веб-записей. Управляет токенами аутентификации для учетных записей Microsoft и веб-аккаунтов.'; breaks_en='Microsoft Store sign-in fails. Some modern app logins fail.'; breaks_ru='Вход в Microsoft Store не работает. Некоторые Modern-приложения не входят.' }
    'TimeBrokerSvc' = @{ category='System'; risk='Moderate'; ram='<5 MB'; desc_en='Time Broker Service. Manages background activity timers for UWP apps.'; desc_ru='Брокер времени. Управляет таймерами фоновой активности для UWP-приложений.'; breaks_en='Background tasks in UWP apps may not execute on time.'; breaks_ru='Фоновые задачи в UWP-приложениях могут не выполняться вовремя.' }
    'DispBrokerDesktopSvc' = @{ category='System'; risk='Moderate'; ram='<5 MB'; desc_en='Display Policy Service. Manages multi-monitor display configurations.'; desc_ru='Служба политики отображения. Управляет конфигурациями нескольких мониторов.'; breaks_en='Multi-monitor configuration may not work properly.'; breaks_ru='Конфигурация нескольких мониторов может работать неправильно.' }
    'DisplayEnhancementService' = @{ category='System'; risk='Safe'; ram='<10 MB'; desc_en='Display Enhancement Service. Manages display enhancements like HDR, auto-brightness, color calibration.'; desc_ru='Служба улучшения отображения. Управляет улучшениями дисплея: HDR, автоконтраст, калибровка цвета.'; breaks_en='HDR, auto-brightness, display enhancements may stop working.'; breaks_ru='HDR, автоконтраст, улучшения дисплея могут не работать.' }
    'InstallService' = @{ category='System'; risk='Moderate'; ram='<10 MB'; desc_en='Microsoft Store Install Service. Manages app installs from Microsoft Store.'; desc_ru='Служба установки Microsoft Store. Управляет установкой приложений из Microsoft Store.'; breaks_en='Microsoft Store app installs, updates, and uninstalls may fail.'; breaks_ru='Установка, обновление и удаление приложений из Microsoft Store могут не работать.' }
    'NcbService' = @{ category='Network'; risk='Safe'; ram='<5 MB'; desc_en='Network Connection Broker. Manages network connectivity for modern apps.'; desc_ru='Посредник подключений к сети. Управляет сетевыми подключениями для современных приложений.'; breaks_en='Modern apps may not get network connectivity notifications.'; breaks_ru='Современные приложения могут не получать уведомления о сетевом подключении.' }
    'CoreMessagingRegistrar' = @{ category='System'; risk='Critical'; ram='<5 MB'; desc_en='CoreMessaging. Manages communication between system components. Critical for Windows operation.'; desc_ru='CoreMessaging. Управляет коммуникацией между системными компонентами. Критична для работы Windows.'; breaks_en='System communication breaks. Many components fail.'; breaks_ru='Коммуникация между компонентами системы сломана. Множество отказов.' }
    'ShellHWDetection' = @{ category='System'; risk='Safe'; ram='<5 MB'; desc_en='Shell Hardware Detection. Provides auto-play notifications for hardware (USB drives, CDs, phones).'; desc_ru='Определение оборудования оболочки. Предоставляет автозапуск для оборудования (USB-диски, CD, телефоны).'; breaks_en='No auto-play prompts. USB drives, CDs not auto-detected in Explorer.'; breaks_ru='Нет автозапуска. USB-диски, CD не обнаруживаются автоматически в Проводнике.' }
    'WinRM' = @{ category='System'; risk='Safe'; ram='<10 MB'; desc_en='Windows Remote Management. Allows remote PowerShell and WMI management via WS-Management protocol.'; desc_ru='Служба удаленного управления Windows. Позволяет удаленное управление PowerShell и WMI через протокол WS-Management.'; breaks_en='Remote PowerShell/WMI management does not work. No impact for typical users.'; breaks_ru='Удаленное управление PowerShell/WMI не работает. Без последствий для обычных пользователей.' }
}

$script:ServicePatterns = @(
    @{ Pattern='Amnezia*'; Data=@{ category='3rd-Party'; risk='Moderate'; ram='<15 MB'; desc_en='Amnezia VPN. Secure VPN tunnel service.'; desc_ru='Amnezia VPN. Сервис безопасного VPN-туннеля.'; breaks_en='Amnezia VPN stops working.'; breaks_ru='Amnezia VPN не работает.' } }
    @{ Pattern='Yandex*'; Data=@{ category='3rd-Party'; risk='Safe'; ram='<10 MB'; desc_en='Yandex software service.'; desc_ru='Служба Яндекс.'; breaks_en='Yandex software may stop working.'; breaks_ru='Программное обеспечение Яндекса может не работать.' } }
    @{ Pattern='Radmin*'; Data=@{ category='3rd-Party'; risk='Moderate'; ram='<10 MB'; desc_en='Radmin VPN. Remote admin VPN service.'; desc_ru='Radmin VPN. Сервис удаленного администрирования.'; breaks_en='Radmin VPN stops working.'; breaks_ru='Radmin VPN не работает.' } }
    @{ Pattern='uvnc*'; Data=@{ category='3rd-Party'; risk='Moderate'; ram='<15 MB'; desc_en='UltraVNC. Remote desktop service.'; desc_ru='UltraVNC. Служба удаленного рабочего стола.'; breaks_en='UltraVNC remote access stops working.'; breaks_ru='UltraVNC удаленный доступ не работает.' } }
    @{ Pattern='Office*'; Data=@{ category='3rd-Party'; risk='Moderate'; ram='<30 MB'; desc_en='Microsoft Office service.'; desc_ru='Служба Microsoft Office.'; breaks_en='Office features (activation, updates) may break.'; breaks_ru='Функции Office (активация, обновления) могут сломаться.' } }
)

function Get-ServiceDescription($svcName) {
    if ($script:ServiceDescriptions.ContainsKey($svcName)) { return $script:ServiceDescriptions[$svcName] }
    foreach ($p in $script:ServicePatterns) { if ($svcName -like $p.Pattern) { return $p.Data } }
    return @{ category='Other'; risk='Unknown'; ram='Unknown'; desc_en='No detailed description available.'; desc_ru='Нет подробного описания.'; breaks_en='Unknown. Research before disabling.'; breaks_ru='Неизвестно. Изучите перед отключением.' }
}

# ═══════════════════════════════════════════════════════════════════
# Service Data Loading
# ═══════════════════════════════════════════════════════════════════
function Load-ServiceData {
    $svcs = Get-Service | Sort-Object Name
    $data = $script:storedData
    $script:ServiceCache = @()
    foreach ($s in $svcs) {
        $desc = Get-ServiceDescription $s.Name
        $lastRun = 'Never'
        if ($data.history.ContainsKey($s.Name) -and $data.history[$s.Name].Count -gt 0) {
            $lastStart = $data.history[$s.Name] | Where-Object { $_.Action -eq 'Started' } | Select-Object -Last 1
            if ($lastStart) { $lastRun = $lastStart.Timestamp }
        }
        $st = $s.StartType.ToString()
        $script:ServiceCache += [PSCustomObject]@{
            Name        = $s.Name
            DisplayName = $s.DisplayName
            Status      = $s.Status.ToString()
            StartType   = $st
            LastRun     = $lastRun
            Category    = $desc.category
            Risk        = $desc.risk
            Description = $desc
        }
    }
}

function RefreshGrid {
    $filter = $txtSearch.Text.ToLower()
    $catFilter = $cmbCategory.SelectedItem
    $rows = $script:ServiceCache | Where-Object {
        ($_.Name.ToLower().Contains($filter) -or $_.DisplayName.ToLower().Contains($filter)) -and
        ($catFilter -eq 'All' -or $_.Category -eq $catFilter)
    }
    $grid.DataSource = $null
    $grid.Rows.Clear()
    foreach ($r in $rows) {
        $idx = $grid.Rows.Add($r.Name, $r.DisplayName, $r.Status, $r.StartType, $r.LastRun, $r.Category, $r.Risk)
        if ($script:storedData.testPending.ContainsKey($r.Name)) {
            $grid.Rows[$idx].DefaultCellStyle.BackColor = [System.Drawing.Color]::LightSalmon
        } elseif ($r.Status -eq 'Stopped' -and $r.StartType -eq 'Disabled') {
            $grid.Rows[$idx].DefaultCellStyle.BackColor = [System.Drawing.Color]::LightCoral
        } elseif ($r.Status -eq 'Stopped' -and $r.StartType -eq 'Manual' -and $r.LastRun -ne 'Never') {
            $grid.Rows[$idx].DefaultCellStyle.BackColor = [System.Drawing.Color]::LightYellow
        }
    }
}

# ═══════════════════════════════════════════════════════════════════
# Service Actions
# ═══════════════════════════════════════════════════════════════════
function Get-SelectedService {
    if ($grid.SelectedRows.Count -eq 0) { return $null }
    $name = $grid.SelectedRows[0].Cells[0].Value
    return Get-Service -Name $name -ErrorAction SilentlyContinue
}

function Get-SelectedServiceData {
    if ($grid.SelectedRows.Count -eq 0) { return $null }
    $name = $grid.SelectedRows[0].Cells[0].Value
    return $script:ServiceCache | Where-Object { $_.Name -eq $name }
}

function Log-History($svcName, $action) {
    $data = $script:storedData
    if (-not $data.history.ContainsKey($svcName)) { $data.history[$svcName] = @() }
    $data.history[$svcName] += @{ Timestamp = (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'); Action = $action }
    if ($data.history[$svcName].Count -gt 50) { $data.history[$svcName] = $data.history[$svcName][-50..-1] }
    Save-StoredData $data
}

function Start-ServiceAction {
    $svc = Get-SelectedService
    if (-not $svc) { return }
    try {
        Start-Service -Name $svc.Name -ErrorAction Stop
        Log-History $svc.Name 'Started'
        Load-ServiceData
        RefreshGrid
    } catch {
        $errText = $_.Exception.Message
        [System.Windows.Forms.MessageBox]::Show((tr 'err_fail_start') + " " + $errText, (tr 'app_title'))
    }
}

function Stop-ServiceAction {
    $svc = Get-SelectedService
    if (-not $svc) { return }
    $title = tr 'app_title'
    $msg = [string]::Format((tr 'confirm_stop'), $svc.Name)
    $r = [System.Windows.Forms.MessageBox]::Show($msg, $title, 'YesNo', 'Warning')
    if ($r -eq 'No') { return }
    try {
        Stop-Service -Name $svc.Name -Force -ErrorAction Stop
        Log-History $svc.Name 'Stopped'
        Load-ServiceData
        RefreshGrid
    } catch {
        $errText = $_.Exception.Message
        [System.Windows.Forms.MessageBox]::Show((tr 'err_fail_stop') + " " + $errText, (tr 'app_title'))
    }
}

function Restart-ServiceAction {
    $svc = Get-SelectedService
    if (-not $svc) { return }
    try {
        Restart-Service -Name $svc.Name -Force -ErrorAction Stop
        Log-History $svc.Name 'Restarted'
        Load-ServiceData
        RefreshGrid
    } catch {
        $errText = $_.Exception.Message
        [System.Windows.Forms.MessageBox]::Show((tr 'err_fail_start') + " " + $errText, (tr 'app_title'))
    }
}

function Change-StartTypeAction {
    $svc = Get-SelectedService
    if (-not $svc) { return }
    $map = @{ 'Automatic'='Automatic'; 'Auto (Delayed)'='AutomaticDelayedStart'; 'Manual'='Manual'; 'Disabled'='Disabled' }
    $newType = $map[$cmbStartType.Text]
    if (-not $newType) { return }
    try {
        Set-Service -Name $svc.Name -StartupType $newType -ErrorAction Stop
        Log-History $svc.Name "StartType->$newType"
        Load-ServiceData
        RefreshGrid
    } catch {
        $errText = $_.Exception.Message
        [System.Windows.Forms.MessageBox]::Show((tr 'err_fail_change') + " " + $errText, (tr 'app_title'))
    }
}

function UpdateDescriptionPanel {
    $svcData = Get-SelectedServiceData
    $noSel = (tr 'no_selection')
    if (-not $svcData) { $lblNoSelection.Text = $noSel; $lblNoSelection.Visible = $true; return }
    $lblNoSelection.Visible = $false
    $d = $svcData.Description
    $lang = $script:current_lang
    $descGrid.Controls.Clear()
    $row = 0
    $h = @( 'Category', 'Risk', 'RAM', 'StartType' )
    $v = @( $d.category, $d.risk, $d.ram, $svcData.StartType )
    if ($lang -eq 'ru') {
        $h += 'Description'; $v += $d.desc_ru
        $h += 'If disabled'; $v += $d.breaks_ru
    } else {
        $h += 'Description'; $v += $d.desc_en
        $h += 'If disabled'; $v += $d.breaks_en
    }
    for ($i = 0; $i -lt $h.Count; $i++) {
        $l = New-Object System.Windows.Forms.Label
        $l.Text = $h[$i] + ":"
        $l.Font = New-Object System.Drawing.Font('Segoe UI', 9, [System.Drawing.FontStyle]::Bold)
        $l.AutoSize = $true
        $descGrid.Controls.Add($l, 0, $i)
        $t = New-Object System.Windows.Forms.Label
        $t.Text = $v[$i]
        $t.AutoSize = $true
        $t.MaximumSize = New-Object System.Drawing.Size(450, 0)
        $descGrid.Controls.Add($t, 1, $i)
    }
}

# ═══════════════════════════════════════════════════════════════════
# Test Mode
# ═══════════════════════════════════════════════════════════════════
$script:TestTimers = @{}
$script:TestElapsed = @{}

function Start-TestModeAction {
    $svc = Get-SelectedService
    if (-not $svc) { return }
    $svcName = $svc.Name
    $data = $script:storedData
    if ($data.testPending.ContainsKey($svcName)) {
        [System.Windows.Forms.MessageBox]::Show([string]::Format((tr 'test_in_progress'), $svcName), (tr 'app_title'))
        return
    }

    $originalType = $svc.StartType.ToString()
    $expiry = (Get-Date).AddMinutes(4).ToString('yyyy-MM-dd HH:mm:ss')
    $wasRunning = ($svc.Status -eq 'Running')
    $data.testPending[$svcName] = @{ OriginalStartType=$originalType; ExpiryISO=$expiry; WasRunning=$wasRunning }
    Save-StoredData $data

    try {
        if ($svc.Status -eq 'Running') { Stop-Service -Name $svcName -Force -ErrorAction Stop }
        Set-Service -Name $svcName -StartupType Disabled -ErrorAction Stop
        Log-History $svcName 'Test-Disabled'
    } catch {
        $errText = $_.Exception.Message
        [System.Windows.Forms.MessageBox]::Show((tr 'err_fail_change') + " " + $errText, $svcName)
        $data.testPending.Remove($svcName); Save-StoredData $data; return
    }

    $panelTest.Visible = $true
    $panelTest.BackColor = [System.Drawing.Color]::FromArgb(200, 255, 200)
    $script:TestElapsed[$svcName] = 0

    $timer = New-Object System.Windows.Forms.Timer
    $timer.Interval = 1000
    $timer.Add_Tick({
        $script:TestElapsed[$svcName]++
        $remaining = 240 - $script:TestElapsed[$svcName]
        if ($remaining -le 0) { $timer.Stop(); $timer.Dispose(); $script:TestTimers.Remove($svcName); Rollback-SingleTest $svcName; return }
        if ($remaining -le 60) { $panelTest.BackColor = [System.Drawing.Color]::FromArgb(255, 200, 200) }
        elseif ($remaining -le 120) { $panelTest.BackColor = [System.Drawing.Color]::FromArgb(255, 255, 200) }
        Update-TestPanel
    })
    $script:TestTimers[$svcName] = $timer
    $timer.Start()
    Load-ServiceData; RefreshGrid
    Update-TestPanel
}

function Update-TestPanel {
    $sb = New-Object System.Text.StringBuilder
    foreach ($svcName in $script:storedData.testPending.Keys) {
        $remaining = if ($script:TestElapsed.ContainsKey($svcName)) { 240 - $script:TestElapsed[$svcName] } else { 240 }
        if ($remaining -lt 0) { $remaining = 0 }
        $mins = [math]::Floor($remaining / 60)
        $secs = $remaining % 60
        $entry = $script:storedData.testPending[$svcName]
        $sb.AppendLine([string]::Format((tr 'test_panel_msg'), $svcName, $entry.OriginalStartType, $mins, $secs))
    }
    $lblTestMsg.Text = $sb.ToString().Trim()
}

function Confirm-TestMode {
    $svc = Get-SelectedService
    if (-not $svc) { foreach ($name in $script:storedData.testPending.Keys.Clone()) { Complete-TestMode $name }; return }
    Complete-TestMode $svc.Name
}

function Complete-TestMode($ServiceName) {
    $data = $script:storedData
    if (-not $data.testPending.ContainsKey($ServiceName)) { return }
    if ($script:TestTimers.ContainsKey($ServiceName)) { $script:TestTimers[$ServiceName].Stop(); $script:TestTimers[$ServiceName].Dispose(); $script:TestTimers.Remove($ServiceName) }
    $script:TestElapsed.Remove($ServiceName)
    $data.testPending.Remove($ServiceName)
    Save-StoredData $data
    Log-History $ServiceName 'Test-Confirmed-Disabled'
    if ($data.testPending.Count -eq 0) { $panelTest.Visible = $false }
    Update-TestPanel; Load-ServiceData; RefreshGrid
}

function Rollback-TestMode {
    $svc = Get-SelectedService
    if (-not $svc) { foreach ($name in $script:storedData.testPending.Keys.Clone()) { Rollback-SingleTest $name }; return }
    Rollback-SingleTest $svc.Name
}

function Rollback-SingleTest($ServiceName) {
    $data = $script:storedData
    if (-not $data.testPending.ContainsKey($ServiceName)) { return }
    $entry = $data.testPending[$ServiceName]
    if ($script:TestTimers.ContainsKey($ServiceName)) { $script:TestTimers[$ServiceName].Stop(); $script:TestTimers[$ServiceName].Dispose(); $script:TestTimers.Remove($ServiceName) }
    $script:TestElapsed.Remove($ServiceName)
    try {
        Set-Service -Name $ServiceName -StartupType $entry.OriginalStartType -ErrorAction Stop
        if ($entry.WasRunning -eq $true) { Start-Service -Name $ServiceName -ErrorAction SilentlyContinue }
        Log-History $ServiceName "Test-RolledBack->$($entry.OriginalStartType)"
    } catch {
        $errText = $_.Exception.Message
        [System.Windows.Forms.MessageBox]::Show([string]::Format((tr 'rollback_fail'), $ServiceName, $errText), (tr 'app_title'))
    }
    $data.testPending.Remove($ServiceName); Save-StoredData $data
    if ($data.testPending.Count -eq 0) { $panelTest.Visible = $false }
    Update-TestPanel; Load-ServiceData; RefreshGrid
}

function Check-StaleTestPending {
    $data = $script:storedData
    $now = Get-Date
    $changed = $false
    foreach ($svcName in $data.testPending.Keys.Clone()) {
        try {
            $expiry = [datetime]::ParseExact($data.testPending[$svcName].ExpiryISO, 'yyyy-MM-dd HH:mm:ss', $null)
            if ($expiry -le $now) {
                $origType = $data.testPending[$svcName].OriginalStartType
                Set-Service -Name $svcName -StartupType $origType -ErrorAction SilentlyContinue
                if ($data.testPending[$svcName].WasRunning) { Start-Service -Name $svcName -ErrorAction SilentlyContinue }
                $data.testPending.Remove($svcName); $changed = $true
            }
        } catch { $data.testPending.Remove($svcName); $changed = $true }
    }
    $regTestPath = "$script:RegPath\TestPending"
    if (Test-Path $regTestPath) {
        Get-ChildItem $regTestPath | ForEach-Object {
            $svcName = $_.PSChildName
            if (-not $data.testPending.ContainsKey($svcName)) {
                try {
                    $prop = Get-ItemProperty -Path $_.PSPath -Name 'OriginalStartType' -ErrorAction SilentlyContinue
                    if ($prop) { Set-Service -Name $svcName -StartupType $prop.OriginalStartType -ErrorAction SilentlyContinue }
                } catch {}
                Remove-Item -Path $_.PSPath -Recurse -Force -ErrorAction SilentlyContinue; $changed = $true
            }
        }
    }
    if ($changed) { Save-StoredData $data }
}

# ═══════════════════════════════════════════════════════════════════
# Max Enable
# ═══════════════════════════════════════════════════════════════════
function Invoke-MaxEnable {
    $svcs = Get-Service
    $title = tr 'app_title'
    $msg = [string]::Format((tr 'maxenable_confirm'), $svcs.Count)
    $r = [System.Windows.Forms.MessageBox]::Show($msg, $title, 'YesNo', 'Warning')
    if ($r -eq 'No') { return }

    $progressForm = New-Object System.Windows.Forms.Form
    $progressForm.Text = tr 'enable_all'
    $progressForm.Size = New-Object System.Drawing.Size(400, 100)
    $progressForm.StartPosition = 'CenterParent'
    $progressBar = New-Object System.Windows.Forms.ProgressBar
    $progressBar.Dock = 'Fill'
    $progressBar.Minimum = 0; $progressBar.Maximum = $svcs.Count
    $progressForm.Controls.Add($progressBar); $progressForm.Show()

    $i = 0
    foreach ($s in $svcs) {
        try {
            if ($s.StartType -eq 'Disabled') { Set-Service -Name $s.Name -StartupType Manual -ErrorAction SilentlyContinue }
            if ($s.Status -ne 'Running') { Start-Service -Name $s.Name -ErrorAction SilentlyContinue }
        } catch {}
        $i++; $progressBar.Value = $i; [System.Windows.Forms.Application]::DoEvents()
    }
    $progressForm.Close()
    Log-History 'SYSTEM' 'Max-Enable'; Load-ServiceData; RefreshGrid
    [System.Windows.Forms.MessageBox]::Show((tr 'all_enabled'), (tr 'app_title'))
}

# ═══════════════════════════════════════════════════════════════════
# Optimize
# ═══════════════════════════════════════════════════════════════════
function Show-OptimizeDialog {
    $candidates = $script:ServiceCache | Where-Object {
        $_.Status -eq 'Stopped' -and $_.StartType -eq 'Manual' -and $_.LastRun -ne 'Never' -and $_.Risk -ne 'Critical'
    }
    if ($candidates.Count -eq 0) {
        [System.Windows.Forms.MessageBox]::Show((tr 'no_candidates'), (tr 'app_title')); return
    }

    $optForm = New-Object System.Windows.Forms.Form
    $optForm.Text = tr 'optimize_title'; $optForm.Size = New-Object System.Drawing.Size(650, 450); $optForm.StartPosition = 'CenterParent'

    $lbl = New-Object System.Windows.Forms.Label; $lbl.Text = tr 'optimize_desc'; $lbl.Location = New-Object System.Drawing.Point(10,10); $lbl.AutoSize = $true; $optForm.Controls.Add($lbl)

    $optGrid = New-Object System.Windows.Forms.DataGridView
    $optGrid.Location = New-Object System.Drawing.Point(10,35); $optGrid.Size = New-Object System.Drawing.Size(615,310)
    $optGrid.ReadOnly = $false; $optGrid.AllowUserToAddRows = $false; $optGrid.RowHeadersVisible = $false; $optGrid.AutoSizeColumnsMode = 'Fill'

    $chkCol = New-Object System.Windows.Forms.DataGridViewCheckBoxColumn; $chkCol.Width = 30; $optGrid.Columns.Add($chkCol) | Out-Null
    $nCol = New-Object System.Windows.Forms.DataGridViewTextBoxColumn; $nCol.HeaderText = 'Name'; $nCol.ReadOnly = $true; $nCol.Width = 120; $optGrid.Columns.Add($nCol) | Out-Null
    $dCol = New-Object System.Windows.Forms.DataGridViewTextBoxColumn; $dCol.HeaderText = 'Display Name'; $dCol.ReadOnly = $true; $optGrid.Columns.Add($dCol) | Out-Null
    $rCol = New-Object System.Windows.Forms.DataGridViewTextBoxColumn; $rCol.HeaderText = 'Risk'; $rCol.ReadOnly = $true; $rCol.Width = 60; $optGrid.Columns.Add($rCol) | Out-Null
    $lCol = New-Object System.Windows.Forms.DataGridViewTextBoxColumn; $lCol.HeaderText = 'Last Run'; $lCol.ReadOnly = $true; $lCol.Width = 100; $optGrid.Columns.Add($lCol) | Out-Null

    foreach ($c in $candidates) { $optGrid.Rows.Add($true, $c.Name, $c.DisplayName, $c.Risk, $c.LastRun) }
    $optForm.Controls.Add($optGrid)

    $btnTestAll = New-Object System.Windows.Forms.Button; $btnTestAll.Text = tr 'btn_test_all'; $btnTestAll.Location = New-Object System.Drawing.Point(10,360); $btnTestAll.Width = 100; $optForm.Controls.Add($btnTestAll)
    $btnDisableAll = New-Object System.Windows.Forms.Button; $btnDisableAll.Text = tr 'btn_disable'; $btnDisableAll.Location = New-Object System.Drawing.Point(120,360); $btnDisableAll.Width = 100; $optForm.Controls.Add($btnDisableAll)
    $btnCancel = New-Object System.Windows.Forms.Button; $btnCancel.Text = 'Cancel'; $btnCancel.Location = New-Object System.Drawing.Point(230,360); $btnCancel.Width = 80; $btnCancel.DialogResult = 'Cancel'; $optForm.Controls.Add($btnCancel)

    $btnTestAll.Add_Click({
        foreach ($row in $optGrid.Rows) {
            if ($row.IsNewRow -or $row.Cells[0].Value -ne $true) { continue }
            $name = $row.Cells[1].Value; $data = $script:storedData
            if (-not $data.testPending.ContainsKey($name)) {
                try {
                    $s = Get-Service -Name $name -ErrorAction SilentlyContinue
                    if ($s) {
                        $wasRunning = ($s.Status -eq 'Running'); $data.testPending[$name] = @{ OriginalStartType=$s.StartType.ToString(); ExpiryISO=(Get-Date).AddMinutes(4).ToString('yyyy-MM-dd HH:mm:ss'); WasRunning=$wasRunning }
                        Save-StoredData $data
                        if ($wasRunning) { Stop-Service -Name $name -Force -ErrorAction SilentlyContinue }
                        Set-Service -Name $name -StartupType Disabled -ErrorAction SilentlyContinue
                    }
                } catch {}
            }
        }
        $optForm.Close(); $panelTest.Visible = $true; Update-TestPanel; Load-ServiceData; RefreshGrid
    })

    $btnDisableAll.Add_Click({
        foreach ($row in $optGrid.Rows) {
            if ($row.IsNewRow -or $row.Cells[0].Value -ne $true) { continue }
            $name = $row.Cells[1].Value
            try {
                $s = Get-Service -Name $name -ErrorAction SilentlyContinue
                if ($s) {
                    if ($s.Status -eq 'Running') { Stop-Service -Name $name -Force -ErrorAction SilentlyContinue }
                    Set-Service -Name $name -StartupType Disabled -ErrorAction SilentlyContinue
                    Log-History $name 'Optimize-Disabled'
                }
            } catch {}
        }
        $optForm.Close(); Load-ServiceData; RefreshGrid
    })

    $optForm.ShowDialog()
}

# ═══════════════════════════════════════════════════════════════════
# Presets
# ═══════════════════════════════════════════════════════════════════
$script:BuiltinPresets = @(
    @{ Name='Maximum Performance'; Description='Disable non-essential services for maximum speed'; Changes=@{ 'SysMain'='Disabled';'Themes'='Disabled';'WpnService'='Disabled';'WpnUser*'='Disabled';'DoSvc'='Disabled';'TabletInputService'='Disabled';'stisvc'='Disabled';'DisplayEnhancementService'='Disabled';'cbdhsvc*'='Disabled';'RmSvc'='Disabled';'DPS'='Disabled';'FontCache'='Manual';'BITS'='Manual';'ClickToRunSvc'='Disabled';'Yandex*'='Disabled' } }
    @{ Name='Maximum Security'; Description='Force all security services on'; Changes=@{ 'mpssvc'='Automatic';'wscsvc'='Automatic';'BFE'='Automatic';'CryptSvc'='Automatic';'KeyIso'='Automatic';'PolicyAgent'='Automatic';'CertPropSvc'='Automatic';'WinRM'='Disabled';'SessionEnv'='Disabled';'TermService'='Disabled';'UmRdpService'='Disabled';'bthserv'='Disabled';'BTAGService'='Disabled';'BthAvctpSvc'='Disabled';'LanmanServer'='Disabled' } }
    @{ Name='Printing'; Description='Enable all print-related services'; Changes=@{ 'Spooler'='Automatic';'stisvc'='Automatic';'fdPHost'='Manual';'FDResPub'='Manual' } }
    @{ Name='Audio Production'; Description='Prioritize audio, disable power saving for audio'; Changes=@{ 'Audiosrv'='Automatic';'AudioEndpointBuilder'='Automatic';'BTAGService'='Automatic';'Power'='Manual' } }
    @{ Name='WiFi / Network'; Description='Force all network services on'; Changes=@{ 'Dhcp'='Automatic';'Dnscache'='Automatic';'WlanSvc'='Automatic';'NlaSvc'='Automatic';'Wcmsvc'='Automatic';'nsi'='Automatic';'LanmanWorkstation'='Automatic';'LanmanServer'='Automatic';'BFE'='Automatic';'iphlpsvc'='Automatic';'bthserv'='Automatic';'BTAGService'='Automatic';'BthAvctpSvc'='Automatic';'fdPHost'='Manual';'FDResPub'='Manual';'SSDPSRV'='Manual';'Netman'='Manual';'netprofm'='Manual' } }
    @{ Name='Gaming'; Description='Maximize game performance by killing background services'; Changes=@{ 'SysMain'='Disabled';'Themes'='Disabled';'WpnService'='Disabled';'WpnUser*'='Disabled';'DoSvc'='Disabled';'BITS'='Manual';'UsoSvc'='Manual';'ClickToRunSvc'='Disabled';'Yandex*'='Disabled';'stisvc'='Disabled';'TabletInputService'='Disabled';'DisplayEnhancementService'='Disabled';'cbdhsvc*'='Disabled';'DPS'='Manual';'FontCache'='Manual';'CDPSvc'='Manual';'CDPUser*'='Manual';'RmSvc'='Disabled';'Power'='Manual' } }
    @{ Name='Developer'; Description='Keep developer tools, disable office/consumer services'; Changes=@{ 'ClickToRunSvc'='Disabled';'Yandex*'='Disabled';'Themes'='Manual';'SysMain'='Disabled';'WpnService'='Manual';'WpnUser*'='Manual';'DoSvc'='Manual';'BITS'='Manual';'UsoSvc'='Manual' } }
    @{ Name='Battery Saver'; Description='Aggressive power saving for laptops'; Changes=@{ 'SysMain'='Disabled';'Themes'='Disabled';'WpnService'='Disabled';'WpnUser*'='Disabled';'DoSvc'='Disabled';'BITS'='Manual';'stisvc'='Disabled';'TabletInputService'='Disabled';'DisplayEnhancementService'='Disabled';'cbdhsvc*'='Disabled';'RmSvc'='Disabled';'bthserv'='Disabled';'BTAGService'='Disabled';'BthAvctpSvc'='Disabled';'DPS'='Manual';'FontCache'='Manual';'CDPSvc'='Manual';'CDPUser*'='Manual';'WlanSvc'='Manual';'iphlpsvc'='Disabled' } }
    @{ Name='Bare Minimum'; Description='Only services required to boot and login'; Changes=@{ 'Themes'='Disabled';'SysMain'='Disabled';'Spooler'='Disabled';'WpnService'='Disabled';'WpnUser*'='Disabled';'UsoSvc'='Disabled';'DoSvc'='Disabled';'BITS'='Disabled';'stisvc'='Disabled';'FontCache'='Disabled';'TabletInputService'='Disabled';'DisplayEnhancementService'='Disabled';'cbdhsvc*'='Disabled';'RmSvc'='Disabled';'bthserv'='Disabled';'BTAGService'='Disabled';'BthAvctpSvc'='Disabled';'CDPSvc'='Disabled';'CDPUser*'='Disabled';'DPS'='Disabled';'fdPHost'='Disabled';'FDResPub'='Disabled';'SSDPSRV'='Disabled';'Netman'='Disabled';'netprofm'='Disabled';'SessionEnv'='Disabled';'TermService'='Disabled';'UmRdpService'='Disabled';'WinRM'='Disabled';'PolicyAgent'='Disabled';'CertPropSvc'='Disabled';'DispBrokerDesktopSvc'='Disabled';'TimeBrokerSvc'='Disabled';'InstallService'='Disabled';'NcbService'='Disabled';'W32Time'='Disabled';'ShellHWDetection'='Disabled';'hidserv'='Manual';'EventLog'='Automatic' } }
    @{ Name='Default Windows'; Description='Restore all services to Microsoft default StartTypes'; Changes=@{} }
)

function Apply-PresetAction {
    $presetName = $cmbPresets.SelectedItem
    if (-not $presetName) { return }
    $preset = $script:BuiltinPresets | Where-Object { $_.Name -eq $presetName }
    if (-not $preset) { $preset = $script:storedData.userPresets[$presetName] }
    if (-not $preset) { return }

    $svcCount = if ($preset.Changes.Count -eq 0) { 'all' } else { $preset.Changes.Count.ToString() }
    $title = tr 'app_title'
    $msg = [string]::Format((tr 'preset_apply_confirm'), $svcCount)
    $r = [System.Windows.Forms.MessageBox]::Show($msg, $presetName, 'YesNoCancel', 'Question')
    if ($r -ne 'Yes') { return }

    $mode = [System.Windows.Forms.MessageBox]::Show((tr 'apply_mode_q'), $presetName, 'YesNoCancel', 'Question')
    if ($mode -eq 'Cancel') { return }
    $useTestMode = ($mode -eq 'Yes')

    $svcs = Get-Service
    if ($preset.Changes.Count -eq 0) {
        foreach ($s in $svcs) {
            try {
                $current = (Get-CimInstance Win32_Service -Filter "Name='$($s.Name)'" -ErrorAction SilentlyContinue).StartMode
                if ($current -eq 'Disabled') { Set-Service -Name $s.Name -StartupType Manual -ErrorAction SilentlyContinue }
            } catch {}
        }
    } else {
        foreach ($entry in $preset.Changes.GetEnumerator()) {
            $pattern = $entry.Key; $targetType = $entry.Value
            $matched = $svcs | Where-Object { $_.Name -like $pattern }
            foreach ($s in $matched) {
                if ($useTestMode) {
                    $data = $script:storedData
                    if (-not $data.testPending.ContainsKey($s.Name)) {
                        $wasRunning = ($s.Status -eq 'Running')
                        $data.testPending[$s.Name] = @{ OriginalStartType=$s.StartType.ToString(); ExpiryISO=(Get-Date).AddMinutes(4).ToString('yyyy-MM-dd HH:mm:ss'); WasRunning=$wasRunning }
                        Save-StoredData $data
                        if ($wasRunning) { Stop-Service -Name $s.Name -Force -ErrorAction SilentlyContinue }
                        Set-Service -Name $s.Name -StartupType Disabled -ErrorAction SilentlyContinue
                    }
                } else {
                    try { Set-Service -Name $s.Name -StartupType $targetType -ErrorAction SilentlyContinue; Log-History $s.Name "Preset->$targetType($presetName)" } catch {}
                }
            }
        }
    }
    Load-ServiceData; RefreshGrid
    if ($useTestMode) { $panelTest.Visible = $true; Update-TestPanel }
}

function Save-UserPreset {
    $formSave = New-Object System.Windows.Forms.Form
    $formSave.Text = tr 'preset_save'; $formSave.Size = New-Object System.Drawing.Size(400,150); $formSave.StartPosition = 'CenterParent'
    $lbl = New-Object System.Windows.Forms.Label; $lbl.Text = tr 'preset_name'; $lbl.Location = New-Object System.Drawing.Point(10,20); $lbl.AutoSize = $true; $formSave.Controls.Add($lbl)
    $txt = New-Object System.Windows.Forms.TextBox; $txt.Location = New-Object System.Drawing.Point(10,50); $txt.Width = 360; $formSave.Controls.Add($txt)
    $btnOk = New-Object System.Windows.Forms.Button; $btnOk.Text = 'Save'; $btnOk.Location = New-Object System.Drawing.Point(200,80); $btnOk.DialogResult = 'OK'; $formSave.Controls.Add($btnOk)
    $btnCancel = New-Object System.Windows.Forms.Button; $btnCancel.Text = 'Cancel'; $btnCancel.Location = New-Object System.Drawing.Point(290,80); $btnCancel.DialogResult = 'Cancel'; $formSave.Controls.Add($btnCancel)
    $formSave.AcceptButton = $btnOk; $formSave.CancelButton = $btnCancel
    if ($formSave.ShowDialog() -eq 'OK' -and $txt.Text.Trim().Length -gt 0) {
        $name = $txt.Text.Trim(); $changes = @{}
        Get-Service | ForEach-Object { $changes[$_.Name] = $_.StartType.ToString() }
        $script:storedData.userPresets[$name] = @{ Name=$name; Description='User-defined preset'; Changes=$changes }
        Save-StoredData $script:storedData
        $cmbPresets.Items.Add($name)
    }
}

function Import-UserPreset {
    $ofd = New-Object System.Windows.Forms.OpenFileDialog; $ofd.Filter = 'JSON files (*.json)|*.json|All files (*.*)|*.*'
    if ($ofd.ShowDialog() -eq 'OK') {
        try {
            $preset = Get-Content $ofd.FileName -Raw -Encoding UTF8 | ConvertFrom-Json -AsHashtable
            $name = $preset.Name; if (-not $name) { $name = [System.IO.Path]::GetFileNameWithoutExtension($ofd.FileName) }
            $script:storedData.userPresets[$name] = $preset; Save-StoredData $script:storedData; $cmbPresets.Items.Add($name)
        } catch { [System.Windows.Forms.MessageBox]::Show("Failed to import preset: $_", (tr 'app_title')) }
    }
}

function Export-UserPreset {
    $name = $cmbPresets.SelectedItem; $preset = $script:storedData.userPresets[$name]
    if (-not $preset) { return }
    $sfd = New-Object System.Windows.Forms.SaveFileDialog; $sfd.Filter = 'JSON files (*.json)|*.json'; $sfd.FileName = "$name.json"
    if ($sfd.ShowDialog() -eq 'OK') { $preset | ConvertTo-Json -Depth 10 | Out-File $sfd.FileName -Encoding UTF8 }
}

# ═══════════════════════════════════════════════════════════════════
# GUI
# ═══════════════════════════════════════════════════════════════════
$form = New-Object System.Windows.Forms.Form
$form.Text = tr 'app_title'
$form.Size = New-Object System.Drawing.Size(1000, 750)
$form.StartPosition = 'CenterScreen'
$form.MinimumSize = New-Object System.Drawing.Size(800, 600)

# ── Toolbar ──
$toolstrip = New-Object System.Windows.Forms.ToolStrip; $toolstrip.Padding = New-Object System.Windows.Forms.Padding(4)
$form.Controls.Add($toolstrip)

$txtSearch = New-Object System.Windows.Forms.TextBox; $txtSearch.Width = 180
$toolstrip.Items.Add((New-Object System.Windows.Forms.ToolStripControlHost $txtSearch)); $txtSearch.Text = ''
$txtSearch.PlaceholderText = tr 'search'

$cmbCategory = New-Object System.Windows.Forms.ComboBox; $cmbCategory.DropDownStyle = 'DropDownList'; $cmbCategory.Width = 120
$cmbCategory.Items.AddRange(@('All','Network','Audio','System','Security','Bluetooth','3rd-Party','Other'))
$cmbCategory.SelectedIndex = 0
$toolstrip.Items.Add((New-Object System.Windows.Forms.ToolStripLabel '  '))
$toolstrip.Items.Add((New-Object System.Windows.Forms.ToolStripControlHost $cmbCategory))

$cmbLang = New-Object System.Windows.Forms.ComboBox; $cmbLang.DropDownStyle = 'DropDownList'; $cmbLang.Width = 100
$cmbLang.Items.AddRange(@('English','Russian'))
$cmbLang.SelectedIndex = if ($script:current_lang -eq 'ru') { 1 } else { 0 }
$toolstrip.Items.Add((New-Object System.Windows.Forms.ToolStripSeparator))
$toolstrip.Items.Add((New-Object System.Windows.Forms.ToolStripControlHost $cmbLang))

$cmbPresets = New-Object System.Windows.Forms.ComboBox; $cmbPresets.DropDownStyle = 'DropDownList'; $cmbPresets.Width = 180
foreach ($p in $script:BuiltinPresets) { $cmbPresets.Items.Add($p.Name) }
$toolstrip.Items.Add((New-Object System.Windows.Forms.ToolStripSeparator))
$toolstrip.Items.Add((New-Object System.Windows.Forms.ToolStripControlHost $cmbPresets))

$btnApplyPreset = New-Object System.Windows.Forms.Button; $btnApplyPreset.Text = 'Apply'; $btnApplyPreset.Width = 50
$toolstrip.Items.Add((New-Object System.Windows.Forms.ToolStripControlHost $btnApplyPreset))

$btnSavePreset = New-Object System.Windows.Forms.Button; $btnSavePreset.Text = 'Save'; $btnSavePreset.Width = 40
$btnSavePreset.Add_Click({ Save-UserPreset })
$toolstrip.Items.Add((New-Object System.Windows.Forms.ToolStripControlHost $btnSavePreset))

$btnImportPreset = New-Object System.Windows.Forms.Button; $btnImportPreset.Text = 'Import'; $btnImportPreset.Width = 50
$btnImportPreset.Add_Click({ Import-UserPreset })
$toolstrip.Items.Add((New-Object System.Windows.Forms.ToolStripControlHost $btnImportPreset))

$btnExportPreset = New-Object System.Windows.Forms.Button; $btnExportPreset.Text = 'Export'; $btnExportPreset.Width = 50
$btnExportPreset.Add_Click({ Export-UserPreset })
$toolstrip.Items.Add((New-Object System.Windows.Forms.ToolStripControlHost $btnExportPreset))

# ── Test Panel ──
$panelTest = New-Object System.Windows.Forms.Panel; $panelTest.Height = 35
$panelTest.BackColor = [System.Drawing.Color]::FromArgb(200, 255, 200); $panelTest.Visible = $false
$form.Controls.Add($panelTest)

$lblTestMsg = New-Object System.Windows.Forms.Label; $lblTestMsg.AutoSize = $true; $lblTestMsg.Location = New-Object System.Drawing.Point(10,8)
$panelTest.Controls.Add($lblTestMsg)

$btnTestOk = New-Object System.Windows.Forms.Button; $btnTestOk.Text = tr 'test_btn_ok'; $btnTestOk.Location = New-Object System.Drawing.Point(500,5)
$panelTest.Controls.Add($btnTestOk)

$btnTestUndo = New-Object System.Windows.Forms.Button; $btnTestUndo.Text = tr 'test_btn_undo'; $btnTestUndo.Location = New-Object System.Drawing.Point(600,5)
$panelTest.Controls.Add($btnTestUndo)

# ── Grid ──
$grid = New-Object System.Windows.Forms.DataGridView
$grid.Dock = 'Fill'; $grid.ReadOnly = $true; $grid.AllowUserToAddRows = $false; $grid.AllowUserToDeleteRows = $false
$grid.SelectionMode = 'FullRowSelect'; $grid.MultiSelect = $false; $grid.RowHeadersVisible = $false; $grid.AutoSizeColumnsMode = 'Fill'

$cDefs = @(@{H='Service Name';W=150},@{H='Display Name';W=200},@{H='Status';W=70},@{H='StartType';W=90},@{H='Last Run';W=80},@{H='Category';W=80},@{H='Risk';W=55})
foreach ($c in $cDefs) { $col = New-Object System.Windows.Forms.DataGridViewTextBoxColumn; $col.HeaderText = $c.H; $col.Width = $c.W; $col.ReadOnly = $true; $grid.Columns.Add($col) | Out-Null }
$form.Controls.Add($grid)

# ── Bottom split ──
$splitBottom = New-Object System.Windows.Forms.SplitContainer; $splitBottom.Dock = 'Bottom'; $splitBottom.Height = 200; $splitBottom.SplitterDistance = 500

$actionPanel = New-Object System.Windows.Forms.Panel; $actionPanel.Height = 45; $actionPanel.Dock = 'Top'

$btnStart = New-Object System.Windows.Forms.Button; $btnStart.Text = '▶ Start'; $btnStart.Location = New-Object System.Drawing.Point(8,8); $btnStart.Width = 80
$actionPanel.Controls.Add($btnStart)

$btnStop = New-Object System.Windows.Forms.Button; $btnStop.Text = '■ Stop'; $btnStop.Location = New-Object System.Drawing.Point(94,8); $btnStop.Width = 80
$actionPanel.Controls.Add($btnStop)

$btnRestart = New-Object System.Windows.Forms.Button; $btnRestart.Text = '↻ Restart'; $btnRestart.Location = New-Object System.Drawing.Point(180,8); $btnRestart.Width = 80
$actionPanel.Controls.Add($btnRestart)

$cmbStartType = New-Object System.Windows.Forms.ComboBox; $cmbStartType.Location = New-Object System.Drawing.Point(270,8); $cmbStartType.Width = 120; $cmbStartType.DropDownStyle = 'DropDownList'
$cmbStartType.Items.AddRange(@('Automatic','Auto (Delayed)','Manual','Disabled'))
$actionPanel.Controls.Add($cmbStartType)

$btnChangeType = New-Object System.Windows.Forms.Button; $btnChangeType.Text = 'Set'; $btnChangeType.Location = New-Object System.Drawing.Point(396,8); $btnChangeType.Width = 45
$actionPanel.Controls.Add($btnChangeType)

$btnTest = New-Object System.Windows.Forms.Button; $btnTest.Text = '⏱ Test'; $btnTest.Location = New-Object System.Drawing.Point(450,8); $btnTest.Width = 70
$actionPanel.Controls.Add($btnTest)

$btnOptimize = New-Object System.Windows.Forms.Button; $btnOptimize.Text = '⚡ Optimize'; $btnOptimize.Location = New-Object System.Drawing.Point(528,8); $btnOptimize.Width = 80
$actionPanel.Controls.Add($btnOptimize)

$btnMaxEnable = New-Object System.Windows.Forms.Button; $btnMaxEnable.Text = '▲ Max Enable'; $btnMaxEnable.Location = New-Object System.Drawing.Point(614,8); $btnMaxEnable.Width = 90
$actionPanel.Controls.Add($btnMaxEnable)

$splitBottom.Panel1.Controls.Add($actionPanel)

# ── Description panel ──
$descPanel = New-Object System.Windows.Forms.Panel; $descPanel.Dock = 'Fill'
$lblNoSelection = New-Object System.Windows.Forms.Label; $lblNoSelection.Text = tr 'no_selection'; $lblNoSelection.Dock = 'Fill'; $lblNoSelection.TextAlign = 'MiddleCenter'
$descPanel.Controls.Add($lblNoSelection)

$descGrid = New-Object System.Windows.Forms.TableLayoutPanel; $descGrid.ColumnCount = 2; $descGrid.Dock = 'Fill'; $descGrid.Visible = $false; $descGrid.AutoSize = $true
$descPanel.Controls.Add($descGrid)

$splitBottom.Panel2.Controls.Add($descPanel)

$form.Controls.Add($splitBottom)

# ═══════════════════════════════════════════════════════════════════
# Event Wiring
# ═══════════════════════════════════════════════════════════════════
$cmbLang.Add_SelectedIndexChanged({
    $script:current_lang = if ($cmbLang.SelectedIndex -eq 1) { 'ru' } else { 'en' }
    $script:storedData.settings.Language = $script:current_lang; Save-StoredData $script:storedData
    [System.Windows.Forms.MessageBox]::Show((tr 'lang_changed'), (tr 'app_title'))
})
$txtSearch.Add_TextChanged({ RefreshGrid })
$cmbCategory.Add_SelectedIndexChanged({ RefreshGrid })
$grid.Add_SelectionChanged({ UpdateDescriptionPanel })

$btnStart.Add_Click({ Start-ServiceAction })
$btnStop.Add_Click({ Stop-ServiceAction })
$btnRestart.Add_Click({ Restart-ServiceAction })
$btnChangeType.Add_Click({ Change-StartTypeAction })
$btnTest.Add_Click({ Start-TestModeAction })
$btnOptimize.Add_Click({ Show-OptimizeDialog })
$btnMaxEnable.Add_Click({ Invoke-MaxEnable })
$btnApplyPreset.Add_Click({ Apply-PresetAction })
$btnTestOk.Add_Click({ Confirm-TestMode })
$btnTestUndo.Add_Click({ Rollback-TestMode })

# ═══════════════════════════════════════════════════════════════════
# Startup
# ═══════════════════════════════════════════════════════════════════
if ($script:storedData.settings.WindowX) { $form.StartPosition = 'Manual'; $form.Left = $script:storedData.settings.WindowX; $form.Top = $script:storedData.settings.WindowY; $form.Width = $script:storedData.settings.WindowWidth; $form.Height = $script:storedData.settings.WindowHeight }

$form.Add_Shown({
    Check-StaleTestPending
    Load-ServiceData
    RefreshGrid
})

$form.Add_FormClosing({
    $data = $script:storedData
    $data.settings.WindowX = $form.Left; $data.settings.WindowY = $form.Top; $data.settings.WindowWidth = $form.Width; $data.settings.WindowHeight = $form.Height
    $data.settings.Language = $script:current_lang
    Save-StoredData $data
})

[System.Windows.Forms.Application]::Run($form)
