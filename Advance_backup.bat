@echo off
setlocal enabledelayedexpansion

REM Direktori backup tujuan
set BACKUP_DIR=C:\Users\acer\Desktop\Backup_file

REM File log backup
set LOG_FILE=%BACKUP_DIR%\backup_log.txt

REM Fungsi kirim notifikasi email (menggunakan blat, harus instal blat terlebih dahulu)
REM Konfigurasi email - sesuaikan dengan SMTP server dan kredensial Anda
set SMTP_SERVER=smtp.gmail.com
set SMTP_PORT=587
set EMAIL_FROM=radityautiarahman04@gmail.com
set EMAIL_TO=raditya.firmansyah2160@sma.belajar.id
set EMAIL_USER=radityautiarahman04@gmail.com
set EMAIL_PASS=abxl ahzn upkm jgnl
REM Pilihan folder backup (Selective Backup)
echo Pilih folder yang akan di-backup:
echo 1. Folder_1
echo 2. Folder_2
echo 3. Folder_3
echo 4. Folder_4
echo 5. Folder_5
echo 6. Folder_6
echo 7. Folder_7
echo 8. Folder_8
echo 9. Folder_9
echo 10. Folder_10
set /p folderChoice=Masukkan nomor pilihan (misal 1): 

if "%folderChoice%"=="1" set SOURCE=%USERPROFILE%\Desktop\SimulasiDrive_D\Folder_1
if "%folderChoice%"=="2" set SOURCE=%USERPROFILE%\Desktop\SimulasiDrive_D\Folder_2
if "%folderChoice%"=="3" set SOURCE=%USERPROFILE%\Desktop\SimulasiDrive_D\Folder_3
if "%folderChoice%"=="4" set SOURCE=%USERPROFILE%\Desktop\SimulasiDrive_D\Folder_4
if "%folderChoice%"=="5" set SOURCE=%USERPROFILE%\Desktop\SimulasiDrive_D\Folder_5
if "%folderChoice%"=="6" set SOURCE=%USERPROFILE%\Desktop\SimulasiDrive_D\Folder_6
if "%folderChoice%"=="7" set SOURCE=%USERPROFILE%\Desktop\SimulasiDrive_D\Folder_7
if "%folderChoice%"=="8" set SOURCE=%USERPROFILE%\Desktop\SimulasiDrive_D\Folder_8
if "%folderChoice%"=="9" set SOURCE=%USERPROFILE%\Desktop\SimulasiDrive_D\Folder_9
if "%folderChoice%"=="10" set SOURCE=%USERPROFILE%\Desktop\SimulasiDrive_D\Folder_10

if not defined SOURCE (
    echo Pilihan tidak valid.
    exit /b 1
)

REM ======= Scheduled Backup =======
set /p INTERVAL=Masukkan interval backup (menit): 
if "%INTERVAL%"=="" set INTERVAL=10

REM Membuat direktori backup jika belum ada
if not exist "%BACKUP_DIR%" mkdir "%BACKUP_DIR%"

REM Fungsi backup incremental (backup file yang berubah)
:backup_loop
set TIMESTAMP=%DATE:~10,4%%DATE:~4,2%%DATE:~7,2%_%TIME:~0,2%%TIME:~3,2%%TIME:~6,2%
set TIMESTAMP=%TIMESTAMP: =0%
set CURRENT_BACKUP=%BACKUP_DIR%\backup_%TIMESTAMP%

echo Memulai backup incremental...
mkdir "%CURRENT_BACKUP%"

REM Meng-copy file dan folder berubah saja (incremental dengan struktur folder)
robocopy "%SOURCE%" "%CURRENT_BACKUP%" /MIR /R:1 /W:1 /LOG:"%LOG_FILE%" /NJH /NJS

echo Backup selesai pada %DATE% %TIME% >> "%LOG_FILE%"
echo Backup selesai pada %DATE% %TIME%
echo.

REM Kirim email dan cek status
blat -to %EMAIL_TO% -subject "Backup Selesai" -body "Backup sudah selesai pada %DATE% %TIME%." -server %SMTP_SERVER%:%SMTP_PORT% -f %EMAIL_FROM% -u %EMAIL_USER% -pw "%EMAIL_PASS%" > temp_blat.log 2>&1
if %errorlevel%==0 (
     echo Email gagal dikirim. Cek konfigurasi atau log error. >> "%LOG_FILE%"
    echo Email gagal dikirim! Error code: %errorlevel%
) else (
    echo Email berhasil dikirim ke %EMAIL_TO%. >> "%LOG_FILE%"
    echo Email berhasil dikirim!
)
del temp_blat.log 

REM Hitung detik dan tunggu
set /a SECONDS=%INTERVAL%*60
echo Menunggu %INTERVAL% menit (%SECONDS% detik) sebelum backup berikutnya...
timeout /t %SECONDS% /nobreak >nul

goto backup_loop
pause