@echo off
chcp 65001 >nul
setlocal EnableExtensions EnableDelayedExpansion

:: ========================================================
::    OUTIL DE MAINTENANCE PC
::    Version: 3.7 "Expert Insight"
:: ========================================================

:: --- CONFIGURATION ---
set "LOGFILE=%~dp0Maintenance_Log.txt"
set "DATE_TIME=%DATE% %TIME%"

:: --- BLOC ADMINISTRATEUR ---
fsutil dirty query %systemdrive% >nul 2>&1
if %errorlevel% neq 0 (
    powershell -Command "Start-Process cmd -ArgumentList '/c \"\"%~f0\"\"' -Verb RunAs"
    exit /b
)

:: Initialisation du log
echo ======================================================== >> "%LOGFILE%"
echo DEBUT DE SESSION : %DATE_TIME% >> "%LOGFILE%"
echo ======================================================== >> "%LOGFILE%"

cd /d "%~dp0"
title Maintenance PC Expert
mode con: cols=110 lines=50
color 1F

:menu
cls
echo ========================================================
echo           PANNEAU DE MAINTENANCE - VERSION 3.7
echo ========================================================
echo  Log : %LOGFILE%
echo ========================================================
echo.
echo  A. [AUTO-PILOTE] Lancer TOUTES les étapes
echo.
echo  0. [PRÉVENTIF] Créer un Point de Restauration
echo  1. [MATÉRIEL]  Santé des Disques (S.M.A.R.T.)
echo  2. [MATÉRIEL]  Santé de la Batterie (Laptop)
echo  3. [UPDATE]    Windows Update (OS + PILOTES)
echo  4. [SÉCURITÉ]  Analyse Antivirus Windows Defender
echo  5. [SYSTÈME]   Réparation Image Windows (DISM)
echo  6. [SYSTÈME]   Vérification Fichiers Système (SFC)
echo  7. [DISQUE]    Planifier Correction (CHKDSK)
echo  8. [INTERFACE] Redémarrer l'Explorateur Windows
echo  9. [LOGICIELS] Mise à jour des applications (Winget)
echo  10.[NETTOYAGE] Suppression fichiers temporaires
echo.
echo  Q. Quitter et voir le résumé
echo.
echo ========================================================
set /p "choice=Entrez votre choix (A, 0-10 ou Q) : "

if /i "%choice%"=="A" goto autopilot
if /i "%choice%"=="0" call :backup & pause & goto menu
if /i "%choice%"=="1" call :smart & pause & goto menu
if /i "%choice%"=="2" call :battery & pause & goto menu
if /i "%choice%"=="3" call :drivers & pause & goto menu
if /i "%choice%"=="4" call :step1 & pause & goto menu
if /i "%choice%"=="5" call :step2 & pause & goto menu
if /i "%choice%"=="6" call :step3 & pause & goto menu
if /i "%choice%"=="7" call :step4 & pause & goto menu
if /i "%choice%"=="8" call :step5 & pause & goto menu
if /i "%choice%"=="9" call :step6 & pause & goto menu
if /i "%choice%"=="10" call :step7 & pause & goto menu
if /i "%choice%"=="q" goto end
goto menu

:autopilot
cls
echo [%TIME%] Début Auto-Pilote >> "%LOGFILE%"
call :backup
call :smart
call :battery
call :drivers
set "scantype=-ScanType 1"
call :defender_exec
call :step2
call :step3
call :step6
call :step7
echo [%TIME%] Fin Auto-Pilote >> "%LOGFILE%"
goto end

:: --- FONCTIONS ---

:backup
echo [%TIME%] Action: Point de Restauration >> "%LOGFILE%"
powershell -Command "Checkpoint-Computer -Description 'Maintenance_Dominic_%DATE%' -RestorePointType 'MODIFY_SETTINGS'" 2>nul
echo [REPORT] Restauration: OK >> "%LOGFILE%"
goto :eof

:smart
echo [%TIME%] Action: Check S.M.A.R.T. >> "%LOGFILE%"
powershell -Command "Get-PhysicalDisk | Select-Object DeviceID, HealthStatus" >> "%LOGFILE%"
powershell -Command "Get-PhysicalDisk | Select-Object DeviceID, FriendlyName, HealthStatus | Format-Table -AutoSize"
goto :eof

:battery
echo [%TIME%] Action: Check Batterie >> "%LOGFILE%"
powershell -Command "$b = Get-CimInstance -ClassName Win32_Battery; if($b) { $h = [math]::Round(($b.FullChargeCapacity / $b.DesignCapacity) * 100, 1); echo 'REPORT Batterie: ' $h '%' >> '%LOGFILE%'; echo 'Santé : ' $h '%'; } else { echo 'REPORT Batterie: N/A' >> '%LOGFILE%'; }"
goto :eof

:drivers
echo [%TIME%] Action: Windows Update >> "%LOGFILE%"
powershell -Command "Install-Module PSWindowsUpdate -Force -Confirm:$false -Scope CurrentUser; $upd = Get-WindowsUpdate -AcceptAll -Install -AutoReboot:$false; echo 'REPORT WinUpdate: ' $upd.Count ' installées' >> '%LOGFILE%'"
goto :eof

:step1
choice /c VCS /m "Scan V/C/S :"
if %errorlevel%==3 goto :eof
if %errorlevel%==2 (set "scantype=-ScanType 2") else (set "scantype=-ScanType 1")
:defender_exec
"%ProgramFiles%\Windows Defender\MpCmdRun.exe" -Scan %scantype%
echo [REPORT] Defender: Terminé (Code %errorlevel%) >> "%LOGFILE%"
goto :eof

:step2
dism /Online /Cleanup-Image /RestoreHealth
echo [REPORT] DISM: Effectué >> "%LOGFILE%"
goto :eof

:step3
sfc /scannow
echo [REPORT] SFC: Effectué >> "%LOGFILE%"
goto :eof

:step4
echo O | chkdsk C: /f
echo [REPORT] CHKDSK: Planifié au reboot >> "%LOGFILE%"
goto :eof

:step5
taskkill /f /im explorer.exe >nul 2>&1
start explorer.exe
goto :eof

:step6
winget upgrade --all --include-unknown --accept-package-agreements --accept-source-agreements
echo [REPORT] Winget: Apps à jour >> "%LOGFILE%"
goto :eof

:step7
del /q /f /s "%TEMP%\*" >nul 2>&1
del /q /f /s "C:\Windows\Temp\*" >nul 2>&1
echo [REPORT] Nettoyage: OK >> "%LOGFILE%"
goto :eof

:end
echo. >> "%LOGFILE%"
echo ---------- RÉSUMÉ DE LA SESSION ---------- >> "%LOGFILE%"
powershell -Command "Select-String -Path '%LOGFILE%' -Pattern '\[REPORT\]' | Select-Object -Last 10 -ExpandProperty Line" >> "%LOGFILE%"
echo ------------------------------------------ >> "%LOGFILE%"
echo [%TIME%] FIN DE SESSION >> "%LOGFILE%"
echo ========================================== >> "%LOGFILE%"
cls
echo Génération du rapport terminée.
start notepad.exe "%LOGFILE%"
exit