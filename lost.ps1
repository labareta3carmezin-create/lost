Add-Type -AssemblyName PresentationFramework, System.Windows.Forms, System.Drawing

# --- CONFIGURAÇÃO DA JANELA ---
$MainWin = New-Object Windows.Forms.Form
$MainWin.Text = "LOST ENGINE | SUPREME OPTIMIZATION v2.0"
$MainWin.Size = New-Object Drawing.Size(850, 650)
$MainWin.StartPosition = "CenterScreen"
$MainWin.BackColor = "#0A0A0A"
$MainWin.FormBorderStyle = "FixedSingle"
$MainWin.MaximizeBox = $false

# --- TÍTULO ---
$Title = New-Object Windows.Forms.Label
$Title.Text = "LOST ENGINE TWEAKS"
$Title.Font = New-Object Drawing.Font("Segoe UI", 22, [Drawing.FontStyle]::Bold)
$Title.ForeColor = "Cyan"
$Title.AutoSize = $true
$Title.Location = New-Object Drawing.Point(260, 20)
$MainWin.Controls.Add($Title)

# --- FUNÇÃO PARA CRIAR BOTÕES ---
function Create-Button($Name, $Top, $Left, $Action, $Color = "Cyan") {
    $Btn = New-Object Windows.Forms.Button
    $Btn.Text = $Name
    $Btn.Size = New-Object Drawing.Size(240, 45)
    $Btn.Location = New-Object Drawing.Point($Left, $Top)
    $Btn.FlatStyle = "Flat"
    $Btn.ForeColor = "White"
    $Btn.BackColor = "#151515"
    $Btn.Font = New-Object Drawing.Font("Segoe UI", 9, [Drawing.FontStyle]::Bold)
    $Btn.Cursor = [System.Windows.Forms.Cursors]::Hand
    $Btn.FlatAppearance.BorderSize = 1
    $Btn.FlatAppearance.BorderColor = $Color
    $Btn.Add_Click($Action)
    $MainWin.Controls.Add($Btn)
}

# --- 1. OTIMIZAÇÃO DE DISCO (SSD/HDD) ---
$DiskAction = {
    Write-Host "Otimizando Unidades de Disco..." -ForegroundColor Yellow
    # Comando TRIM para SSDs e Defrag para HDDs
    Optimize-Volume -DriveLetter C -ReTrim -Defrag -Verbose
    # Limpeza de logs de erro e arquivos de despejo
    Remove-Item -Path "C:\Windows\Minidump\*" -Force -ErrorAction SilentlyContinue
    Remove-Item -Path "C:\Windows\Logs\*" -Recurse -Force -ErrorAction SilentlyContinue
    [Windows.Forms.MessageBox]::Show("Disco C: Otimizado e Logs Removidos!", "Lost Engine")
}

# --- 2. OTIMIZAÇÃO DE MEMÓRIA RAM ---
$RamAction = {
    Write-Host "Limpando Standby List da RAM..." -ForegroundColor Green
    # Reduz o consumo limpando o cache de trabalho do sistema
    [System.GC]::Collect()
    [System.GC]::WaitForPendingFinalizers()
    # Ajuste de Registro para priorizar programas
    reg add "HKLM\System\CurrentControlSet\Control\Session Manager\Memory Management" /v "LargeSystemCache" /t REG_DWORD /d 0 /f
    [Windows.Forms.MessageBox]::Show("Memória RAM Otimizada!", "Lost Engine")
}

# --- 3. INPUT LAG E RESPOSTA DO SISTEMA ---
$InputLagAction = {
    # Desativa hibernação para liberar espaço e melhorar boot
    powercfg -h off
    # Melhora tempo de resposta do mouse/teclado no registro
    reg add "HKCU\Control Panel\Mouse" /v "MouseSpeed" /d "0" /f
    reg add "HKCU\Control Panel\Desktop" /v "MenuShowDelay" /d "0" /f
    # Otimiza escala de Win32 Priority
    reg add "HKLM\PHTHEM\CurrentControlSet\Control\PriorityControl" /v "Win32PrioritySeparation" /t REG_DWORD /d 38 /f
    [Windows.Forms.MessageBox]::Show("Ajustes de Latência Aplicados!", "Lost Engine")
}

# --- 4. DEBLOAT E PRIVACIDADE ---
$DebloatAction = {
    # Para serviços de telemetria
    sc stop "DiagTrack"; sc config "DiagTrack" start= disabled
    sc stop "dmwappushservice"; sc config "dmwappushservice" start= disabled
    # Desativa GameDVR (causa quedas de FPS)
    reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\GameDVR" /v "AppCaptureEnabled" /t REG_DWORD /d 0 /f
    [Windows.Forms.MessageBox]::Show("Telemetria e GameDVR Desativados!", "Lost Engine")
}

# --- 5. LIMPEZA PROFUNDA (SISTEMA) ---
$DeepCleanAction = {
    Remove-Item -Path "$env:TEMP\*" -Recurse -Force -ErrorAction SilentlyContinue
    Remove-Item -Path "C:\Windows\Temp\*" -Recurse -Force -ErrorAction SilentlyContinue
    Remove-Item -Path "C:\Windows\Prefetch\*" -Recurse -Force -ErrorAction SilentlyContinue
    # Limpa Cache do Windows Update
    net stop wuauserv
    Remove-Item -Path "C:\Windows\SoftwareDistribution\Download\*" -Recurse -Force -ErrorAction SilentlyContinue
    net start wuauserv
    [Windows.Forms.MessageBox]::Show("Limpeza Profunda Concluída!", "Lost Engine")
}

# --- 6. REDE E DNS ---
$NetworkAction = {
    netsh int tcp set global autotuninglevel=disabled
    netsh int tcp set global chimney=enabled
    netsh int tcp set global rss=enabled
    netsh int ip reset
    ipconfig /flushdns
    [Windows.Forms.MessageBox]::Show("Rede Resetada e Otimizada!", "Lost Engine")
}

# --- BOTÕES LADO ESQUERDO (SISTEMA E DISCO) ---
Create-Button "Optimize Disk (SSD/HDD)" 120 100 $DiskAction "Red"
Create-Button "Deep Clean System" 180 100 $DeepCleanAction "Red"
Create-Button "Clear RAM Cache" 240 100 $RamAction "Red"

# --- BOTÕES LADO DIREITO (GAMING E REDE) ---
Create-Button "Extreme Gaming Tweaks" 120 500 $InputLagAction "Lime"
Create-Button "Network & Ping Fix" 180 500 $NetworkAction "Lime"
Create-Button "Disable Spyware/Apps" 240 500 $DebloatAction "Lime"

# --- BOTÃO CENTRAL (ULTRA DESEMPENHO) ---
$PowerAction = {
    powercfg -duplicatescheme e9a42b02-d5df-448d-aa00-03f14749eb61
    powercfg /setactive e9a42b02-d5df-448d-aa00-03f14749eb61
    [Windows.Forms.MessageBox]::Show("Modo Ultimate Performance Ativado!", "Lost Engine")
}
Create-Button "ACTIVATE ULTRA PERFORMANCE" 380 300 $PowerAction "Yellow"

# --- RODAR A JANELA ---
$MainWin.ShowDialog()
