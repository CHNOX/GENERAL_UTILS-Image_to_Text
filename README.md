# Image to Text — OCR con Tesseract e Python

Strumento per estrarre il testo dalle immagini tramite OCR (Optical Character Recognition). Si scelgono una o più immagini da una finestra di Windows; il testo estratto viene mostrato nella console e salvato in un file `output.txt`.

Si usa in due modi:

| Modo | Come si avvia | Serve Python? |
|---|---|---|
| **Eseguibile** | doppio clic su `ImageToText.exe` | no |
| **Sorgente** | `python image_to_text.py` | sì, con le librerie di `requirements.txt` |

In entrambi i casi serve **Tesseract OCR** installato sul PC: è il motore che legge il testo, e non è incluso nell'eseguibile. `setup.bat` lo installa da solo.

---

## Funzionalità

- Selezione di **una o più immagini** insieme dalla finestra standard di Windows (Ctrl+clic per sceglierne diverse)
- OCR in **italiano + inglese** (fallback su solo inglese se il language pack italiano non è disponibile)
- Formati supportati: `.png`, `.jpg`, `.jpeg`, `.bmp`, `.tiff`, `.tif`, `.webp`
- Testo stampato nella console e salvato in **`output.txt` nella cartella della prima immagine** selezionata, con un blocco `=== nomefile ===` per ogni immagine
- Nomi di file e cartelle con lettere accentate supportati

> ⚠️ `output.txt` viene **sovrascritto** a ogni elaborazione nella stessa cartella: se un risultato serve, va rinominato prima di rilanciare.

---

## Requisiti di sistema

| Requisito | Quando serve | Versione minima |
|---|---|---|
| Windows | sempre | 10 o 11 |
| Tesseract OCR | sempre | 5.x |
| Language pack `ita` e `eng` | sempre | — |
| Python | solo per lanciare il sorgente o rigenerare l'eseguibile | 3.8+ |

Il programma cerca Tesseract in `C:\Program Files\Tesseract-OCR\tesseract.exe` e i language pack in `%USERPROFILE%\tessdata\`. Sono i percorsi in cui li installa `setup.bat`.

---

## Setup automatico (consigliato)

Doppio clic su **`setup.bat`**, oppure da terminale:

```cmd
setup.bat
```

| Passo | Cosa fa | Senza Python |
|---|---|---|
| 1 | Cerca Python nel PATH | lo segnala e continua: all'eseguibile non serve |
| 2 | Installa `pytesseract` e `Pillow` da `requirements.txt` | saltato |
| 3 | Installa Tesseract dall'installer in `installers\`, oppure tramite `winget` se l'installer manca; salta se Tesseract è già presente | uguale |
| 4 | Copia `ita.traineddata` (da `installers\`, oppure scaricato da GitHub) ed `eng.traineddata` in `%USERPROFILE%\tessdata\` | uguale |
| 5 | Verifica che Tesseract trovi le lingue `ita` ed `eng` e, se c'è Python, che le librerie si importino | solo le lingue |

Alla fine indica come avviare il programma.

> **Note:** l'installazione di Tesseract chiede i permessi di amministratore. `winget` è incluso in Windows 10 (build 1809+) e Windows 11; se non è disponibile, vedi il Metodo B al punto 3 dell'installazione manuale.

---

## Utilizzo

### Con l'eseguibile

1. Doppio clic su `ImageToText.exe`. Il file funziona da solo e può essere copiato dove è più comodo, per esempio sul Desktop
2. Nella finestra che si apre, selezionare una o più immagini
3. Il testo estratto compare nella console e viene salvato in `output.txt`
4. Premere Invio per chiudere la console

### Dal sorgente

```bash
python image_to_text.py
```

I passi sono gli stessi; a fine elaborazione la console non attende Invio.

### Esempio

```
Immagini scelte:  C:\foto\pagina1.jpg, C:\foto\pagina2.png
File di uscita:   C:\foto\output.txt
```

Contenuto di `output.txt`:

```
=== pagina1.jpg ===
<testo della prima immagine>

=== pagina2.png ===
<testo della seconda immagine>
```

Per una prova rapida c'è `test.jpg`: il testo atteso, «GINO PINO PILOTINO», è in `test.txt`.

---

## Rigenerare l'eseguibile

Dopo una modifica a `image_to_text.py`, doppio clic su **`build_exe.bat`** (serve Python). Lo script:

1. installa le dipendenze di `requirements.txt` e PyInstaller
2. genera l'eseguibile con PyInstaller in modalità `--onefile`
3. copia `dist\ImageToText.exe` nella radice del repository, al posto della versione precedente

> Chiudere `ImageToText.exe` prima di rigenerarlo: se è aperto, la copia fallisce.

PyInstaller viene lanciato escludendo `numpy`, `pandas`, `openpyxl`, `cryptography`, `matplotlib`, `scipy` e `tkinter`: `pytesseract` caricherebbe i primi se installati, ma il programma non li usa. Con quei moduli inclusi l'eseguibile passa da circa 15 MB a circa 74 MB.

`ImageToText.exe` è versionato nel repository, come gli installer in `installers/`, per poterlo usare su un PC senza Python subito dopo il clone. Le cartelle `build/` e `dist/` e il file `.spec` sono file di lavoro di PyInstaller, ignorati da git.

---

## Installazione manuale passo per passo

### 1. Clonare il repository

```bash
git clone https://github.com/CHNOX/UTILS_GENERAL-Image_to_Text.git
cd UTILS_GENERAL-Image_to_Text
```

---

### 2. Installare le dipendenze Python

Serve solo per lanciare il sorgente o rigenerare l'eseguibile.

```bash
pip install -r requirements.txt
```

Questo installa:
- `pytesseract` — wrapper Python per Tesseract
- `Pillow` — libreria di elaborazione immagini

---

### 3. Installare Tesseract OCR (motore binario)

`pytesseract` è solo un wrapper Python: il vero motore OCR è **Tesseract**, un programma esterno che deve essere installato separatamente sul sistema.

#### Metodo A — tramite `winget` (consigliato, automatico)

Aprire un terminale e lanciare:

```bash
winget install --id UB-Mannheim.TesseractOCR --accept-package-agreements --accept-source-agreements
```

Questo scarica e installa automaticamente Tesseract dalla build ufficiale per Windows mantenuta da [UB-Mannheim](https://github.com/UB-Mannheim/tesseract/wiki).

#### Metodo B — installazione manuale

1. Lanciare l'installer presente in `installers\`, oppure scaricare `tesseract-ocr-w64-setup-*.exe` da https://github.com/UB-Mannheim/tesseract/wiki
2. Seguire la procedura guidata

> Il percorso di installazione predefinito è: `C:\Program Files\Tesseract-OCR\tesseract.exe`

---

### 4. Installare il language pack italiano

L'installazione base di Tesseract include solo l'inglese (`eng`). Per l'italiano è necessario aggiungere il file `ita.traineddata`, presente anche in `installers\`.

#### Problema di permessi su `Program Files`

La cartella `C:\Program Files\Tesseract-OCR\tessdata\` richiede privilegi di amministratore per la scrittura. Per evitare questo problema, i file di lingua vengono copiati in una cartella nella home utente e lo script vi punta tramite la variabile d'ambiente `TESSDATA_PREFIX`.

#### Step 4.1 — Scaricare `ita.traineddata` (se non si usa quello in `installers\`)

Aprire PowerShell ed eseguire:

```powershell
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
(New-Object System.Net.WebClient).DownloadFile(
    'https://github.com/tesseract-ocr/tessdata/raw/main/ita.traineddata',
    "$env:TEMP\ita.traineddata"
)
```

#### Step 4.2 — Creare la cartella tessdata utente e copiare i file

```cmd
mkdir %USERPROFILE%\tessdata
copy %TEMP%\ita.traineddata %USERPROFILE%\tessdata\ita.traineddata
copy "C:\Program Files\Tesseract-OCR\tessdata\eng.traineddata" %USERPROFILE%\tessdata\eng.traineddata
```

Risultato atteso nella cartella `%USERPROFILE%\tessdata\`:

```
C:\Users\<utente>\tessdata\
├── eng.traineddata
└── ita.traineddata
```

---

### 5. Configurazione nello script

Lo script è già preconfigurato con i percorsi corretti. Le righe chiave in [image_to_text.py](image_to_text.py) sono:

```python
pytesseract.pytesseract.tesseract_cmd = r"C:\Program Files\Tesseract-OCR\tesseract.exe"
os.environ["TESSDATA_PREFIX"] = str(Path.home() / "tessdata")
```

- `tesseract_cmd` — indica a `pytesseract` dove si trova il binario Tesseract
- `TESSDATA_PREFIX` — indica a Tesseract dove cercare i file `.traineddata` delle lingue

> Se Tesseract è installato in un percorso diverso da quello predefinito, aggiornare la riga `tesseract_cmd` e **rigenerare l'eseguibile** con `build_exe.bat`: il percorso è scritto nel programma, anche nella versione `.exe`.

---

### 6. Verifica dell'installazione

Senza Python, interrogando Tesseract direttamente:

```cmd
set TESSDATA_PREFIX=%USERPROFILE%\tessdata
"C:\Program Files\Tesseract-OCR\tesseract.exe" --list-langs
```

Con Python:

```bash
python -c "
import pytesseract, os
from pathlib import Path
pytesseract.pytesseract.tesseract_cmd = r'C:\Program Files\Tesseract-OCR\tesseract.exe'
os.environ['TESSDATA_PREFIX'] = str(Path.home() / 'tessdata')
print('Lingue disponibili:', pytesseract.get_languages())
"
```

In entrambi i casi devono comparire `eng` e `ita`.

---

## Struttura del progetto

```
UTILS_GENERAL-Image_to_Text/
├── ImageToText.exe       # Eseguibile pronto all'uso (generato da build_exe.bat)
├── image_to_text.py      # Sorgente del programma
├── requirements.txt      # Dipendenze Python
├── setup.bat             # Setup automatico: Tesseract, lingue e, se c'è Python, le librerie
├── build_exe.bat         # Rigenera ImageToText.exe dal sorgente
├── installers/           # Per il setup offline, versionati nel repository
│   ├── tesseract-ocr-w64-setup-5.4.0.20240606.exe   # Installer Tesseract per Windows 64-bit
│   └── ita.traineddata                              # Language pack italiano
├── test.jpg              # Immagine di prova
├── test.txt              # Testo atteso dall'immagine di prova
└── README.md             # Questa documentazione
```

> `setup.bat` usa la cartella `installers/` per un setup completamente offline; se i file non ci fossero, li scaricherebbe da internet.

---

## Problemi noti e soluzioni

### Windows blocca `ImageToText.exe`

**Causa:** gli eseguibili generati con PyInstaller vengono a volte segnalati da Windows Defender o SmartScreen anche quando non contengono nulla di pericoloso.

**Soluzione:** in SmartScreen scegliere «Ulteriori informazioni» → «Esegui comunque». Se Defender lo mette in quarantena, ripristinarlo da Sicurezza di Windows → Protezione da virus e minacce → Cronologia protezione. In alternativa, usare il programma dal sorgente con `python image_to_text.py`.

---

### `TesseractNotFoundError`

**Causa:** Tesseract non è installato nel percorso che il programma si aspetta.

**Soluzione:** verificare che esista `C:\Program Files\Tesseract-OCR\tesseract.exe`, oppure lanciare `setup.bat`. Per trovare il percorso reale di Tesseract sul proprio sistema:

```powershell
Get-Command tesseract | Select-Object -ExpandProperty Source
```

Se è diverso, aggiornare `tesseract_cmd` nello script e rigenerare l'eseguibile (vedi il punto 5 dell'installazione manuale).

---

### `TesseractError: Failed loading language 'ita'`

**Causa:** il file `ita.traineddata` non è presente nella cartella tessdata configurata.

**Soluzione:** lanciare `setup.bat`, oppure ripetere il **punto 4** dell'installazione manuale. Per verificare che il file esista:

```powershell
Test-Path "$env:USERPROFILE\tessdata\ita.traineddata"
# Deve restituire: True
```

---

### `ModuleNotFoundError: No module named 'pytesseract'`

**Causa:** le librerie sono installate per un'altra versione di Python rispetto a quella che risponde al comando `python` (succede quando sul PC convivono più versioni).

**Soluzione:** installarle per la versione in uso con `python -m pip install -r requirements.txt`, oppure usare l'eseguibile, che le contiene già.

---

### `TypeError: unsupported operand type(s) for |: 'type' and 'NoneType'`

**Causa:** la sintassi `Path | None` nei type hint richiede Python 3.10+, e `list[Path]` richiede 3.9+. Python 3.8 non le supporta.

**Soluzione:** usare i tipi di `typing`, compatibili con Python 3.8+. Lo script corrente lo fa già:

```python
from typing import List

def select_images() -> List[Path]:
    ...
```

---

### Il testo estratto è di scarsa qualità

La qualità dell'OCR dipende direttamente dalla qualità dell'immagine. Per risultati migliori:

- Usare immagini ad alta risoluzione (almeno 300 DPI)
- Preferire testo scuro su sfondo chiaro con buon contrasto
- Evitare immagini sfocate, ruotate o con forte rumore di sfondo
- I formati `.png` e `.tiff` (senza compressione lossy) danno risultati migliori rispetto a `.jpg`

---

## Licenza

Questo progetto è rilasciato per uso personale. Tesseract OCR è rilasciato sotto licenza [Apache 2.0](https://github.com/tesseract-ocr/tesseract/blob/main/LICENSE).
