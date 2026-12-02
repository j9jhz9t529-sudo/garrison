# Garrison PC Accelerator - masaustu uygulamalari icin UI Automation yardimcisi (kurulumsuz, Windows'un kendi UIA'si)
# Ekran goruntusu yerine metin doner. Tarayicilara ve terminallere bilerek dokunmaz.
# ARKA PLAN MODU (varsayilan, 02.12.2026): kullanici PC'yi kullanirken is yapar. Fareyi oynatmaz, pencereyi one getirmez,
#   simge durumundaki pencereyi geri yuklemez, odagi calmaz. Fare/odak gerekiyorsa isi YAPMAZ, nedenini soyler.
#   -Onde: fare/odak kullanimina izin verir; yine de once kullanici -BostaSn saniye bosta kalana kadar bekler (en cok 30 sn),
#   isten sonra fare konumunu ve onceki one pencereyi geri koyar. Bu betigin kendisi de dusuk oncelikle (BelowNormal) calisir.
# Kullanim:
#   uia.ps1 pencereler [-Ara metin]
#   uia.ps1 bosta                                       (kullanici kac sn'dir bosta + on pencere)
#   uia.ps1 liste  -Pencere <hwnd|baslik|surec> [-Ad metin] [-Tur Button,Edit,...] [-Max 60]
#   uia.ps1 oku    -Pencere ...                         (gorunen metinler)
#   uia.ps1 tikla  -Pencere ... -Ad 'Hesap ekle' [-Tur Button] [-Sira 1] [-Onde]
#   uia.ps1 yaz    -Pencere ... [-Ad 'alan adi'] -Metin 'deger' [-Onde]
#   uia.ps1 bekle  -Pencere ... -Ad 'Basarili' [-Sure 30]
#   uia.ps1 kapat  -Pencere <hwnd>                      (tek pencereyi kapatir)
param(
    [Parameter(Position = 0)][string]$Komut = 'pencereler',
    [string]$Pencere = '',
    [string]$Ad = '',
    [string[]]$Tur = @(),
    [string]$Metin = '',
    [string]$Ara = '',
    [int]$Sira = 1,
    [int]$Max = 60,
    [int]$Sure = 30,
    [switch]$Onde,
    [int]$BostaSn = 5
)
$ErrorActionPreference = 'Stop'
try { [Console]::OutputEncoding = [Text.Encoding]::UTF8 } catch {}
try { [Diagnostics.Process]::GetCurrentProcess().PriorityClass = 'BelowNormal' } catch {}   # kullanicinin PC'sini yavaslatma
Add-Type -AssemblyName UIAutomationClient, UIAutomationTypes
$A = [Windows.Automation.AutomationElement]
$TS = [Windows.Automation.TreeScope]
$sw = [Diagnostics.Stopwatch]::StartNew()
$script:Not = ''

# Bu yardimci bu sureclere dokunmaz: tarayicilar Claude in Chrome / playwright-cli ile,
# terminaller Bash/PowerShell araciyla kullanilir (computer-use sinirlarini dolanmamak icin).
$yasak = '^(chrome|msedge|firefox|brave|opera|vivaldi|iexplore|WindowsTerminal|OpenConsole|conhost|cmd|powershell|pwsh|Code|claude|wt)$'

if (-not ('Garrison.U32' -as [type])) {
    Add-Type -Namespace Garrison -Name U32 -MemberDefinition @'
[StructLayout(LayoutKind.Sequential)] public struct POINT { public int X; public int Y; }
[StructLayout(LayoutKind.Sequential)] public struct LASTINPUTINFO { public uint cbSize; public uint dwTime; }
[DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
[DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
[DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int c);
[DllImport("user32.dll")] public static extern bool IsIconic(IntPtr h);
[DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
[DllImport("user32.dll")] public static extern bool GetCursorPos(out POINT p);
[DllImport("user32.dll")] public static extern bool GetLastInputInfo(ref LASTINPUTINFO i);
[DllImport("kernel32.dll")] public static extern uint GetTickCount();
[DllImport("user32.dll")] public static extern void mouse_event(uint f, uint x, uint y, uint d, IntPtr e);
[DllImport("user32.dll")] public static extern IntPtr SendMessage(IntPtr h, uint m, IntPtr w, IntPtr l);
public static uint IdleMs() {
    LASTINPUTINFO i = new LASTINPUTINFO();
    i.cbSize = (uint)Marshal.SizeOf(typeof(LASTINPUTINFO));
    GetLastInputInfo(ref i);
    return unchecked(GetTickCount() - i.dwTime);
}
'@
}

function Surec($el) { try { (Get-Process -Id $el.Current.ProcessId -ErrorAction Stop).ProcessName } catch { '?' } }

function Bitir([string]$m, [int]$kod = 0) {
    if ($script:Not) { Write-Output $script:Not }
    Write-Output ("$m  (" + $sw.ElapsedMilliseconds + ' ms)'); exit $kod
}

function Pencereler {
    $A::RootElement.FindAll($TS::Children, [Windows.Automation.Condition]::TrueCondition) |
        Where-Object { $_.Current.Name }
}

function Pencere-Bul {
    if (-not $Pencere) { Bitir 'HATA: -Pencere gerekli' 2 }
    $w = $null
    if ($Pencere -match '^\d+$') {
        try { $w = $A::FromHandle([IntPtr][long]$Pencere) } catch { $w = $null }
    } else {
        $adaylar = @(Pencereler | Where-Object { $_.Current.Name -like "*$Pencere*" -or (Surec $_) -eq $Pencere })
        if ($adaylar.Count -gt 0) { $w = $adaylar[0] }
    }
    if (-not $w) { Bitir "HATA: pencere yok: $Pencere" 3 }
    $p = Surec $w
    if ($p -match $yasak) { Bitir "RED: '$p' tarayici/terminal; bu yardimci ona dokunmaz" 4 }
    # Simge durumundaki WebView2/Chromium penceresi icerigini UIA'ya vermez. Geri yuklemek pencereyi kullanicinin
    # ekraninda acar: arka planda dokunma (yalniz not dus), -Onde ile one getirmeden geri yukle.
    $h = [IntPtr]$w.Current.NativeWindowHandle
    if ($h -ne [IntPtr]::Zero -and [Garrison.U32]::IsIconic($h)) {
        if ($Onde) {
            [Garrison.U32]::ShowWindow($h, 4) | Out-Null
            Start-Sleep -Milliseconds 600
        } else {
            $script:Not = 'NOT: pencere simge durumunda; WebView2 (yeni Outlook vb.) icerigi gorunmeyebilir. Arka planda geri yuklenmez; gerekirse -Onde'
        }
    }
    return $w
}

function Ogeler($w) {
    $tum = $w.FindAll($TS::Descendants, [Windows.Automation.Condition]::TrueCondition)
    if ($tum.Count -lt 40) {
        # Chromium/WebView2 erisilebilirlik agacini ilk sorguda kurar; bir kez daha dene
        Start-Sleep -Milliseconds 400
        $tum = $w.FindAll($TS::Descendants, [Windows.Automation.Condition]::TrueCondition)
    }
    $turlar = @($Tur | ForEach-Object { $_ -split ',' } | ForEach-Object { $_.Trim() } | Where-Object { $_ })
    foreach ($e in $tum) {
        $c = $e.Current
        $t = $c.ControlType.ProgrammaticName -replace '^ControlType\.', ''
        if ($turlar.Count -and ($turlar -notcontains $t)) { continue }
        if ($Ad -and ($c.Name -notlike "*$Ad*")) { continue }
        if (-not $c.Name -and $t -ne 'Edit') { continue }
        $e
    }
}

function Hedef($w) {
    $liste = @(Ogeler $w)
    if ($liste.Count -eq 0) { return $null }
    # gorunenler once (gizli menu/sekme ogeleri sona)
    $liste = @($liste | Where-Object { -not $_.Current.IsOffscreen }) + @($liste | Where-Object { $_.Current.IsOffscreen })
    $tam = @($liste | Where-Object { $_.Current.Name -eq $Ad })
    if ($tam.Count -ge $Sira) { return $tam[$Sira - 1] }
    if ($liste.Count -ge $Sira) { return $liste[$Sira - 1] }
    return $null
}

function Tanit($e) {
    $c = $e.Current
    $t = $c.ControlType.ProgrammaticName -replace '^ControlType\.', ''
    $ek = ''
    if (-not $c.IsEnabled) { $ek += ' [pasif]' }
    if ($c.IsOffscreen) { $ek += ' [gizli]' }
    "$t '$($c.Name)'$ek"
}

# Kullanici BostaSn saniye girdi yapmayana kadar bekler (en cok 30 sn); olmazsa fareye dokunmadan vazgecer.
function Bosta-Bekle {
    $son = (Get-Date).AddSeconds(30)
    while ([Garrison.U32]::IdleMs() -lt ($BostaSn * 1000)) {
        if ((Get-Date) -gt $son) { Bitir "KULLANICI AKTIF: $BostaSn sn bosta kalmadi; fareye/odaga dokunulmadi" 10 }
        Start-Sleep -Milliseconds 500
    }
}

function Fare-Tikla($w, $e) {
    if (-not $Onde) {
        Bitir "ARKA PLANDA YAPILAMAZ: oge Invoke/Toggle/Select/Expand desteklemiyor, fare gerekir. Kullanici bostayken -Onde ile dene (fare ve odak sonra geri konur)" 9
    }
    Bosta-Bekle
    $h = [IntPtr]$w.Current.NativeWindowHandle
    $once = [Garrison.U32]::GetForegroundWindow()
    $nokta = New-Object Garrison.U32+POINT
    [Garrison.U32]::GetCursorPos([ref]$nokta) | Out-Null
    [Garrison.U32]::ShowWindow($h, 9) | Out-Null
    [Garrison.U32]::SetForegroundWindow($h) | Out-Null
    Start-Sleep -Milliseconds 150
    $r = $e.Current.BoundingRectangle
    $x = [int]($r.X + $r.Width / 2); $y = [int]($r.Y + $r.Height / 2)
    [Garrison.U32]::SetCursorPos($x, $y) | Out-Null
    [Garrison.U32]::mouse_event(0x2, 0, 0, 0, [IntPtr]::Zero)
    [Garrison.U32]::mouse_event(0x4, 0, 0, 0, [IntPtr]::Zero)
    Start-Sleep -Milliseconds 120
    [Garrison.U32]::SetCursorPos($nokta.X, $nokta.Y) | Out-Null                       # fareyi geri koy
    if ($once -ne [IntPtr]::Zero -and $once -ne $h) { [Garrison.U32]::SetForegroundWindow($once) | Out-Null }   # onceki pencereyi geri getir
}

switch ($Komut) {
    'pencereler' {
        foreach ($w in Pencereler) {
            $p = Surec $w
            if ($Ara -and ($w.Current.Name -notlike "*$Ara*") -and ($p -ne $Ara)) { continue }
            "$($w.Current.NativeWindowHandle) | $p | $($w.Current.Name)"
        }
        Bitir 'TAMAM'
    }
    'bosta' {
        $sn = [int]([Garrison.U32]::IdleMs() / 1000)
        $fg = [Garrison.U32]::GetForegroundWindow()
        $ad = ''
        try { $ad = $A::FromHandle($fg).Current.Name } catch {}
        Bitir ("BOSTA: $sn sn | on pencere: $ad")
    }
    'liste' {
        $w = Pencere-Bul
        $i = 0
        foreach ($e in Ogeler $w) { $i++; if ($i -gt $Max) { "... (+ fazlasi; -Ad/-Tur ile daralt)"; break }; "[$i] " + (Tanit $e) }
        Bitir "TAMAM $([Math]::Min($i, $Max)) oge"
    }
    'oku' {
        $w = Pencere-Bul
        $Tur = @('Text', 'Hyperlink', 'Button', 'Window', 'Edit')
        $seen = @{}
        $i = 0
        foreach ($e in Ogeler $w) {
            $n = $e.Current.Name.Trim()
            if (-not $n -or $seen.ContainsKey($n)) { continue }
            $seen[$n] = 1; $i++
            if ($i -gt $Max) { '...'; break }
            $n
        }
        Bitir 'TAMAM'
    }
    'tikla' {
        if (-not $Ad) { Bitir 'HATA: -Ad gerekli' 2 }
        $w = Pencere-Bul
        $e = Hedef $w
        if (-not $e) { Bitir "YOK: '$Ad'" 5 }
        if (-not $e.Current.IsEnabled) { Bitir ("PASIF: " + (Tanit $e)) 6 }
        $yol = ''
        $tanim = Tanit $e   # tiklamadan once oku; diyalog degisince oge silinir
        $pat = $null
        if ($e.TryGetCurrentPattern([Windows.Automation.InvokePattern]::Pattern, [ref]$pat)) { $pat.Invoke(); $yol = 'invoke' }
        elseif ($e.TryGetCurrentPattern([Windows.Automation.TogglePattern]::Pattern, [ref]$pat)) { $pat.Toggle(); $yol = 'toggle' }
        elseif ($e.TryGetCurrentPattern([Windows.Automation.SelectionItemPattern]::Pattern, [ref]$pat)) { $pat.Select(); $yol = 'select' }
        elseif ($e.TryGetCurrentPattern([Windows.Automation.ExpandCollapsePattern]::Pattern, [ref]$pat)) { $pat.Expand(); $yol = 'expand' }
        else { Fare-Tikla $w $e; $yol = 'fare' }
        Bitir ("TIKLANDI ($yol): " + $tanim)
    }
    'yaz' {
        $w = Pencere-Bul
        if (-not $Tur) { $Tur = @('Edit', 'ComboBox') }
        $e = Hedef $w
        if (-not $e) { Bitir "YOK: yazilacak alan '$Ad'" 5 }
        $pat = $null
        if ($e.TryGetCurrentPattern([Windows.Automation.ValuePattern]::Pattern, [ref]$pat)) {
            if ($Onde) { Bosta-Bekle; try { $e.SetFocus() } catch {} }   # odak yalniz -Onde ile; arka planda dogrudan deger yazilir
            try { $pat.SetValue($Metin) } catch { Bitir ("ARKA PLANDA YAPILAMAZ: alan odaksiz deger kabul etmedi (" + $_.Exception.Message + "); kullanici bostayken -Onde ile dene") 9 }
            Bitir ("YAZILDI: " + (Tanit $e))
        }
        Bitir ("HATA: alan deger kabul etmiyor: " + (Tanit $e)) 7
    }
    'bekle' {
        if (-not $Ad) { Bitir 'HATA: -Ad gerekli' 2 }
        $w = Pencere-Bul
        $son = (Get-Date).AddSeconds($Sure)
        while ((Get-Date) -lt $son) {
            $e = Hedef $w
            if ($e) { Bitir ("GELDI: " + (Tanit $e)) }
            Start-Sleep -Milliseconds 700
        }
        Bitir "ZAMAN ASIMI: '$Ad' $Sure sn icinde gelmedi" 8
    }
    'kapat' {
        $w = Pencere-Bul
        [Garrison.U32]::SendMessage([IntPtr]$w.Current.NativeWindowHandle, 0x0010, [IntPtr]::Zero, [IntPtr]::Zero) | Out-Null
        Bitir "KAPATILDI: $($w.Current.Name)"
    }
    default { Bitir "HATA: bilinmeyen komut '$Komut' (pencereler|bosta|liste|oku|tikla|yaz|bekle|kapat)" 2 }
}
