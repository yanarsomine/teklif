# Yanar Şömine — günlük yedek görevini kontrol eder ve bu klasöre göre yeniden kurar (şifre sormaz)
$ErrorActionPreference = 'Continue'
$Dir = Split-Path -Parent $MyInvocation.MyCommand.Path
$Ad  = 'Yanar Somine Teklif Yedegi'
$Rap = Join-Path $Dir 'Yedekler\gorev-durumu.txt'
New-Item -ItemType Directory -Force -Path (Join-Path $Dir 'Yedekler') | Out-Null
$r = @("Kontrol: $(Get-Date -Format 'dd.MM.yyyy HH:mm')", "Bilgisayar: $env:COMPUTERNAME  Kullanıcı: $env:USERNAME", "Bu klasör: $Dir", '')
$t = Get-ScheduledTask -TaskName $Ad -ErrorAction SilentlyContinue
if ($t) {
  $i = $t | Get-ScheduledTaskInfo
  $r += "ÖNCEKİ GÖREV: durum=$($t.State)  son çalışma=$($i.LastRunTime)  sonuç=$($i.LastTaskResult)  sonraki=$($i.NextRunTime)  kaçırılan=$($i.NumberOfMissedRuns)"
  $r += "  çalıştırdığı: $($t.Actions[0].Execute) $($t.Actions[0].Arguments)"
  $r += "  tetikleyici: $(@($t.Triggers | ForEach-Object { "$($_.StartBoundary) etkin=$($_.Enabled)" }) -join '; ')"
  $r += "  kullanıcı: $($t.Principal.UserId)  oturum: $($t.Principal.LogonType)  pil: $($t.Settings.DisallowStartIfOnBatteries)  kaçırınca başlat: $($t.Settings.StartWhenAvailable)"
} else { $r += 'ÖNCEKİ GÖREV: bulunamadı' }
$act = New-ScheduledTaskAction -Execute 'powershell.exe' -Argument ('-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "{0}"' -f (Join-Path $Dir 'yedek.ps1')) -WorkingDirectory $Dir
$trg = New-ScheduledTaskTrigger -Daily -At '18:00'
$set = New-ScheduledTaskSettingsSet -StartWhenAvailable -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -WakeToRun -ExecutionTimeLimit (New-TimeSpan -Hours 1)
$pr  = New-ScheduledTaskPrincipal -UserId ([Security.Principal.WindowsIdentity]::GetCurrent().Name) -LogonType Interactive -RunLevel Limited
try {
  Register-ScheduledTask -TaskName $Ad -Action $act -Trigger $trg -Settings $set -Principal $pr -Description 'Teklif programındaki tüm kayıtları her gün 18:00 yedekler (bilgisayar kapalıysa açıldığında).' -Force | Out-Null
  $r += ''; $r += 'YENİ GÖREV kuruldu: her gün 18:00, bu klasördeki yedek.ps1 (bilgisayar o saatte kapalıysa açılınca).'
  Start-ScheduledTask -TaskName $Ad; $r += 'Görev şimdi bir kez çalıştırıldı (deneme).'
} catch { $r += "HATA: görev kurulamadı: $($_.Exception.Message)" }
[IO.File]::WriteAllText($Rap, ($r -join "`r`n"), (New-Object Text.UTF8Encoding $true))
$r | ForEach-Object { Write-Host $_ }
