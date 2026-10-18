@echo off
setlocal enabledelayedexpansion
chcp 65001 >nul

:: Cartella dello script (radice del repository)
set "REPO_DIR=%~dp0"
set "INSTALLERS_DIR=%REPO_DIR%installers"
set "TESS_EXE=C:\Program Files\Tesseract-OCR\tesseract.exe"

echo ============================================
echo   Image to Text - Setup automatico
echo ============================================
echo.

:: ─── Step 1: verifica Python ─────────────────
:: Python serve solo per lanciare il sorgente: ImageToText.exe ne fa a meno
echo [1/5] Verifica Python...
python --version >nul 2>&1
if errorlevel 1 (
    set "HAS_PYTHON=0"
    echo   Python non trovato: salto i passi Python.
    echo   Va bene se userai ImageToText.exe, che non ne ha bisogno.
) else (
    set "HAS_PYTHON=1"
    for /f "tokens=*" %%v in ('python --version 2^>^&1') do echo   Trovato: %%v
)
echo.

:: ─── Step 2: dipendenze Python ───────────────
echo [2/5] Installazione dipendenze Python...
if "%HAS_PYTHON%"=="0" (
    echo   Saltato: Python non presente.
) else (
    python -m pip install --upgrade pip --quiet
    python -m pip install -r "%REPO_DIR%requirements.txt"
    if errorlevel 1 (
        echo ERRORE: installazione dipendenze fallita.
        pause
        exit /b 1
    )
    echo   OK - pytesseract e Pillow installati.
)
echo.

:: ─── Step 3: Tesseract OCR ───────────────────
echo [3/5] Installazione Tesseract OCR...
if exist "%TESS_EXE%" (
    echo   Tesseract gia' installato, salto l'installazione.
) else (
    rem Cerca prima il file locale nella cartella installers\
    set "TESS_INSTALLER="
    for %%f in ("%INSTALLERS_DIR%\tesseract-ocr-w64-setup-*.exe") do set "TESS_INSTALLER=%%f"

    if defined TESS_INSTALLER (
        echo   Trovato installer locale: !TESS_INSTALLER!
        echo   Avvio installazione...
        "!TESS_INSTALLER!" /S
        if errorlevel 1 (
            echo ERRORE: installazione Tesseract fallita dall'installer locale.
            pause
            exit /b 1
        )
        echo   OK - Tesseract installato dall'installer locale.
    ) else (
        echo   Installer locale non trovato, scarico tramite winget...
        winget install --id UB-Mannheim.TesseractOCR --accept-package-agreements --accept-source-agreements
        if errorlevel 1 (
            echo ERRORE: installazione Tesseract fallita.
            echo Scarica l'installer manualmente da:
            echo https://github.com/UB-Mannheim/tesseract/wiki
            echo e copialo nella cartella installers\ del repository.
            pause
            exit /b 1
        )
        echo   OK - Tesseract installato tramite winget.
    )
)
echo.

:: ─── Step 4: language pack italiano ─────────────
echo [4/5] Installazione language pack italiano (ita.traineddata)...
if not exist "%USERPROFILE%\tessdata" mkdir "%USERPROFILE%\tessdata"

:: ita.traineddata
if exist "%USERPROFILE%\tessdata\ita.traineddata" (
    echo   ita.traineddata gia' presente in tessdata utente.
) else if exist "%INSTALLERS_DIR%\ita.traineddata" (
    copy "%INSTALLERS_DIR%\ita.traineddata" "%USERPROFILE%\tessdata\ita.traineddata" >nul
    echo   OK - ita.traineddata copiato da installers\ locali.
) else (
    echo   File locale non trovato, scarico da GitHub...
    powershell -NoProfile -Command "[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; (New-Object System.Net.WebClient).DownloadFile('https://github.com/tesseract-ocr/tessdata/raw/main/ita.traineddata', \"%USERPROFILE%\tessdata\ita.traineddata\")"
    if errorlevel 1 (
        echo ERRORE: download ita.traineddata fallito. Controlla la connessione internet.
        pause
        exit /b 1
    )
    echo   OK - ita.traineddata scaricato da GitHub.
)

:: eng.traineddata
if exist "%USERPROFILE%\tessdata\eng.traineddata" (
    echo   eng.traineddata gia' presente in tessdata utente.
) else if exist "C:\Program Files\Tesseract-OCR\tessdata\eng.traineddata" (
    copy "C:\Program Files\Tesseract-OCR\tessdata\eng.traineddata" "%USERPROFILE%\tessdata\eng.traineddata" >nul
    echo   OK - eng.traineddata copiato da Tesseract.
) else (
    echo ATTENZIONE: eng.traineddata non trovato. Tesseract potrebbe non essere ancora nel PATH.
    echo Riavvia il setup dopo aver completato l'installazione di Tesseract.
)
echo.

:: ─── Step 5: verifica finale ──────────────────
:: Si interroga Tesseract direttamente, cosi' la verifica non richiede Python
echo [5/5] Verifica installazione...
if not exist "%TESS_EXE%" (
    echo ERRORE: Tesseract non trovato in "%TESS_EXE%".
    pause
    exit /b 1
)
set "TESSDATA_PREFIX=%USERPROFILE%\tessdata"
set "SETUP_OK=1"
for %%l in (ita eng) do (
    "%TESS_EXE%" --list-langs 2>nul | findstr /x /c:"%%l" >nul
    if errorlevel 1 (
        echo   ERRORE: lingua %%l non trovata in !TESSDATA_PREFIX!
        set "SETUP_OK=0"
    ) else (
        echo   OK - lingua %%l disponibile.
    )
)
if "%HAS_PYTHON%"=="1" (
    python -c "import pytesseract, PIL" >nul 2>&1
    if errorlevel 1 (
        echo   ERRORE: le librerie pytesseract e Pillow non si importano.
        set "SETUP_OK=0"
    ) else (
        echo   OK - librerie Python importabili.
    )
)
if "%SETUP_OK%"=="0" (
    echo ERRORE: verifica fallita. Controlla i passi precedenti.
    pause
    exit /b 1
)
echo.

echo ============================================
echo   Setup completato.
echo ============================================
if exist "%REPO_DIR%ImageToText.exe" (
    echo   Avvia il programma con doppio clic su:
    echo     !REPO_DIR!ImageToText.exe
)
if "%HAS_PYTHON%"=="1" (
    echo   Dal sorgente:  python image_to_text.py
) else if not exist "%REPO_DIR%ImageToText.exe" (
    echo   ATTENZIONE: manca ImageToText.exe e Python non e' installato.
    echo   Copia ImageToText.exe in questa cartella, oppure installa Python.
)
echo.
pause
