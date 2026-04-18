@echo off
setlocal enabledelayedexpansion
chcp 65001 >nul

echo ============================================
echo   Image to Text - Setup automatico
echo ============================================
echo.

:: ─── Step 1: verifica Python ─────────────────
echo [1/5] Verifica Python...
python --version >nul 2>&1
if errorlevel 1 (
    echo ERRORE: Python non trovato nel PATH.
    echo Installa Python 3.8+ da https://www.python.org/downloads/
    echo Assicurati di spuntare "Add Python to PATH" durante l'installazione.
    pause
    exit /b 1
)
for /f "tokens=*" %%v in ('python --version 2^>^&1') do echo   Trovato: %%v
echo.

:: ─── Step 2: dipendenze Python ───────────────
echo [2/5] Installazione dipendenze Python...
python -m pip install --upgrade pip --quiet
python -m pip install -r requirements.txt
if errorlevel 1 (
    echo ERRORE: installazione dipendenze fallita.
    pause
    exit /b 1
)
echo   OK - pytesseract e Pillow installati.
echo.

:: ─── Step 3: Tesseract OCR ───────────────────
echo [3/5] Installazione Tesseract OCR...
if exist "C:\Program Files\Tesseract-OCR\tesseract.exe" (
    echo   Tesseract gia' installato, salto l'installazione.
) else (
    winget install --id UB-Mannheim.TesseractOCR --accept-package-agreements --accept-source-agreements
    if errorlevel 1 (
        echo ERRORE: installazione Tesseract fallita.
        echo Prova il Metodo B: scarica l'installer manuale da
        echo https://github.com/UB-Mannheim/tesseract/wiki
        pause
        exit /b 1
    )
    echo   OK - Tesseract installato.
)
echo.

:: ─── Step 4: language pack italiano ─────────────
echo [4/5] Download language pack italiano (ita.traineddata)...
if exist "%USERPROFILE%\tessdata\ita.traineddata" (
    echo   ita.traineddata gia' presente, salto il download.
) else (
    powershell -NoProfile -Command "[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; (New-Object System.Net.WebClient).DownloadFile('https://github.com/tesseract-ocr/tessdata/raw/main/ita.traineddata', \"$env:TEMP\ita.traineddata\")"
    if errorlevel 1 (
        echo ERRORE: download ita.traineddata fallito. Controlla la connessione internet.
        pause
        exit /b 1
    )

    if not exist "%USERPROFILE%\tessdata" mkdir "%USERPROFILE%\tessdata"

    copy "%TEMP%\ita.traineddata" "%USERPROFILE%\tessdata\ita.traineddata" >nul
    echo   OK - ita.traineddata copiato in %USERPROFILE%\tessdata\
)

if exist "%USERPROFILE%\tessdata\eng.traineddata" (
    echo   eng.traineddata gia' presente.
) else (
    if exist "C:\Program Files\Tesseract-OCR\tessdata\eng.traineddata" (
        copy "C:\Program Files\Tesseract-OCR\tessdata\eng.traineddata" "%USERPROFILE%\tessdata\eng.traineddata" >nul
        echo   OK - eng.traineddata copiato in %USERPROFILE%\tessdata\
    ) else (
        echo ATTENZIONE: eng.traineddata non trovato in C:\Program Files\Tesseract-OCR\tessdata\
        echo Potrebbe essere necessario reinstallare Tesseract o copiare il file manualmente.
    )
)
echo.

:: ─── Step 5: verifica finale ──────────────────
echo [5/5] Verifica installazione...
python -c "import pytesseract, os; from pathlib import Path; pytesseract.pytesseract.tesseract_cmd = r'C:\Program Files\Tesseract-OCR\tesseract.exe'; os.environ['TESSDATA_PREFIX'] = str(Path.home() / 'tessdata'); langs = pytesseract.get_languages(); print('  Lingue disponibili:', langs); print('  OK - Tesseract funziona correttamente') if 'eng' in langs else print('  ATTENZIONE: eng non trovato')"
if errorlevel 1 (
    echo ERRORE: verifica fallita. Controlla i passi precedenti.
    pause
    exit /b 1
)
echo.

echo ============================================
echo   Setup completato! Per avviare il programma:
echo     python image_to_text.py
echo ============================================
echo.
pause
