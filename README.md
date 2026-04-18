# Image to Text — OCR con Tesseract e Python

Strumento da riga di comando per estrarre testo da immagini tramite OCR (Optical Character Recognition). Apre una finestra di dialogo per selezionare un'immagine, estrae il testo contenuto e lo salva in un file `.txt` nella stessa cartella dell'immagine.

---

## Funzionalità

- Selezione dell'immagine tramite finestra grafica (tkinter)
- OCR in **italiano + inglese** (fallback su solo inglese se il language pack non è disponibile)
- Supporto formati: `.png`, `.jpg`, `.jpeg`, `.bmp`, `.tiff`, `.tif`, `.webp`
- Output testuale stampato a terminale e salvato automaticamente come `.txt`

---

## Requisiti di sistema

| Requisito | Versione minima |
|---|---|
| Python | 3.8+ |
| Tesseract OCR | 5.x |
| Sistema operativo | Windows 10/11 |

---

## Dipendenze Python

| Libreria | Scopo |
|---|---|
| `pytesseract` | Interfaccia Python per il motore Tesseract OCR |
| `Pillow` | Apertura e gestione delle immagini |
| `tkinter` | Finestra di dialogo per la selezione del file (inclusa in Python stdlib) |

---

## Setup automatico (consigliato)

Per installare tutto in un solo click, esegui il file `setup.bat` incluso nel repository.

**Come eseguirlo:**

1. Apri Esplora file nella cartella del progetto
2. Fai doppio click su `setup.bat`  
   oppure, da terminale:
   ```cmd
   setup.bat
   ```

Il batch esegue automaticamente tutti i passi seguenti:
- Verifica che Python sia installato e nel PATH
- Installa `pytesseract` e `Pillow` da `requirements.txt`
- Installa Tesseract OCR tramite `winget` (solo se non già presente)
- Scarica il language pack italiano (`ita.traineddata`) da GitHub
- Crea la cartella `%USERPROFILE%\tessdata\` e vi copia `ita.traineddata` ed `eng.traineddata`
- Esegue una verifica finale per confermare che tutto funzioni

> **Nota:** `winget` è incluso in Windows 10 (build 1809+) e Windows 11. Se non è disponibile, usa il Metodo B al punto 3 del setup manuale.

---

## Installazione manuale passo per passo

### 1. Clonare il repository

```bash
git clone <url-repository>
cd Image_to_Text
```

---

### 2. Installare le dipendenze Python

```bash
pip install pytesseract pillow
```

oppure, usando il file `requirements.txt` incluso:

```bash
pip install -r requirements.txt
```

Questo installa:
- `pytesseract 0.3.13` — wrapper Python per Tesseract
- `Pillow 10.x` — libreria di elaborazione immagini

> **Nota:** `tkinter` è già incluso nella installazione standard di Python e non va installato separatamente.

---

### 3. Installare Tesseract OCR (motore binario)

`pytesseract` è solo un wrapper Python: il vero motore OCR è **Tesseract**, un programma esterno che deve essere installato separatamente sul sistema.

#### Metodo A — tramite `winget` (consigliato, automatico)

Aprire un terminale e lanciare:

```bash
winget install --id UB-Mannheim.TesseractOCR --accept-package-agreements --accept-source-agreements
```

Questo scarica e installa automaticamente Tesseract v5.4.0 (~48 MB) dalla build ufficiale per Windows mantenuta da [UB-Mannheim](https://github.com/UB-Mannheim/tesseract/wiki).

#### Metodo B — installazione manuale

1. Aprire: https://github.com/UB-Mannheim/tesseract/wiki
2. Scaricare il file `tesseract-ocr-w64-setup-*.exe`
3. Eseguire l'installer e seguire la procedura guidata

> Il percorso di installazione predefinito è: `C:\Program Files\Tesseract-OCR\tesseract.exe`

---

### 4. Installare il language pack italiano

L'installazione base di Tesseract include solo l'inglese (`eng`). Per l'italiano è necessario aggiungere manualmente il file `ita.traineddata`.

#### Problema di permessi su `Program Files`

La cartella `C:\Program Files\Tesseract-OCR\tessdata\` richiede privilegi di amministratore per la scrittura. Per evitare questo problema, i file di lingua vengono copiati in una cartella nella home utente e lo script viene configurato per puntarvi tramite la variabile d'ambiente `TESSDATA_PREFIX`.

#### Step 4.1 — Scaricare `ita.traineddata`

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

> Se Tesseract è stato installato in un percorso diverso da quello predefinito, aggiornare la riga `tesseract_cmd` di conseguenza.

---

### 6. Verifica dell'installazione

Eseguire questo comando per verificare che tutto sia configurato correttamente:

```bash
python -c "
import pytesseract, os
from pathlib import Path
pytesseract.pytesseract.tesseract_cmd = r'C:\Program Files\Tesseract-OCR\tesseract.exe'
os.environ['TESSDATA_PREFIX'] = str(Path.home() / 'tessdata')
print('Lingue disponibili:', pytesseract.get_languages())
print('OK - Tesseract funziona correttamente')
"
```

Output atteso:

```
Lingue disponibili: ['eng', 'ita']
OK - Tesseract funziona correttamente
```

---

## Utilizzo

```bash
python image_to_text.py
```

1. Si apre una finestra di dialogo: selezionare l'immagine da analizzare
2. L'OCR viene eseguito automaticamente (italiano + inglese)
3. Il testo estratto viene stampato nel terminale
4. Un file `.txt` viene salvato nella stessa cartella dell'immagine con lo stesso nome base

**Esempio:**

```
Input:  C:\foto\documento.jpg
Output: C:\foto\documento.txt
```

---

## Struttura del progetto

```
Image_to_Text/
├── image_to_text.py                            # Script principale
├── requirements.txt                            # Dipendenze Python
├── setup.bat                                   # Setup automatico (installazione con un click)
├── installers/                                 # Installer e file di lingua (non tracciati da git)
│   ├── tesseract-ocr-w64-setup-5.4.0.*.exe    # Installer Tesseract per Windows 64-bit
│   └── ita.traineddata                         # Language pack italiano per Tesseract
└── README.md                                   # Questa documentazione
```

> La cartella `installers/` è esclusa dal tracking git (`.gitignore`) perché contiene file binari di grandi dimensioni (~63 MB totali). Viene usata automaticamente da `setup.bat` se presente, altrimenti i file vengono scaricati da internet.

---

## Problemi noti e soluzioni

### `TypeError: unsupported operand type(s) for |: 'type' and 'NoneType'`

**Causa:** La sintassi `Path | None` nei type hint richiede Python 3.10+. Python 3.8 e 3.9 non la supportano.

**Soluzione:** Usare `Optional[Path]` da `typing`, compatibile con Python 3.8+. Già corretto nello script corrente:

```python
from typing import Optional

def select_image() -> Optional[Path]:
    ...
```

---

### `TesseractNotFoundError`

**Causa:** Tesseract non è nel PATH di sistema oppure `tesseract_cmd` non è configurato nello script.

**Soluzione:** Verificare che la riga seguente sia presente nello script e che il percorso sia corretto:

```python
pytesseract.pytesseract.tesseract_cmd = r"C:\Program Files\Tesseract-OCR\tesseract.exe"
```

Per trovare il percorso reale di Tesseract sul proprio sistema:

```powershell
Get-Command tesseract | Select-Object -ExpandProperty Source
```

---

### `TesseractError: Failed loading language 'ita'`

**Causa:** Il file `ita.traineddata` non è presente nella cartella tessdata configurata.

**Soluzione:** Ripetere il **Step 4** della sezione installazione. Verificare che `TESSDATA_PREFIX` punti alla cartella corretta e che il file esista:

```powershell
Test-Path "$env:USERPROFILE\tessdata\ita.traineddata"
# Deve restituire: True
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
