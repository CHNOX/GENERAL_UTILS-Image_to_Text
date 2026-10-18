@echo off
setlocal
chcp 65001 >nul

:: Rigenera ImageToText.exe dal sorgente image_to_text.py
set "REPO_DIR=%~dp0"
cd /d "%REPO_DIR%"

echo ============================================
echo   Image to Text - Generazione eseguibile
echo ============================================
echo.

:: ─── Step 1: Python e dipendenze ─────────────
echo [1/3] Verifica Python e installazione di PyInstaller...
python --version >nul 2>&1
if errorlevel 1 (
    echo ERRORE: Python non trovato nel PATH. Serve per generare l'eseguibile.
    echo Installa Python 3.8+ da https://www.python.org/downloads/
    pause
    exit /b 1
)
python -m pip install -r requirements.txt pyinstaller --quiet
if errorlevel 1 (
    echo ERRORE: installazione delle dipendenze fallita.
    pause
    exit /b 1
)
echo   OK - dipendenze e PyInstaller installati.
echo.

:: ─── Step 2: generazione con PyInstaller ─────
:: Moduli esclusi: pytesseract li carica se sono installati, ma il programma
:: non li usa. Inclusi, l'eseguibile passa da circa 15 MB a circa 74 MB.
echo [2/3] Generazione dell'eseguibile...
python -m PyInstaller --onefile --clean --noconfirm --log-level WARN --name ImageToText ^
    --exclude-module numpy --exclude-module pandas --exclude-module openpyxl ^
    --exclude-module cryptography --exclude-module matplotlib --exclude-module scipy ^
    --exclude-module tkinter ^
    image_to_text.py
if errorlevel 1 (
    echo ERRORE: generazione con PyInstaller fallita.
    pause
    exit /b 1
)
echo   OK - generato dist\ImageToText.exe
echo.

:: ─── Step 3: copia nella radice del repository ──
echo [3/3] Copia nella cartella del repository...
copy /y "dist\ImageToText.exe" "ImageToText.exe" >nul
if errorlevel 1 (
    echo ERRORE: copia fallita. Se ImageToText.exe e' aperto, chiudilo e rilancia.
    pause
    exit /b 1
)
echo   OK - %REPO_DIR%ImageToText.exe
echo.

echo ============================================
echo   Eseguibile pronto: ImageToText.exe
echo ============================================
echo.
pause
