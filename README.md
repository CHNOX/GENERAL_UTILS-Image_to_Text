# GENERAL_UTILS-Image_to_Text

Estrae testo da un'immagine tramite OCR e lo salva in un file `.txt`.

## Prerequisiti

1. **Python 3.10+**
2. **Tesseract OCR** — scaricalo e installalo da:
   - Windows: https://github.com/UB-Mannheim/tesseract/wiki
   - Assicurati che `tesseract` sia nel PATH oppure aggiungi in `image_to_text.py`:
     ```python
     pytesseract.pytesseract.tesseract_cmd = r"C:\Program Files\Tesseract-OCR\tesseract.exe"
     ```
3. **Language pack italiano** (opzionale): durante l'installazione di Tesseract seleziona "Italian" tra i language data.

## Installazione dipendenze Python

```bash
pip install -r requirements.txt
```

## Utilizzo

```bash
python image_to_text.py
```

1. Si apre una finestra di selezione file — scegli un'immagine (PNG, JPG, BMP, TIFF, WEBP).
2. Il testo estratto viene stampato a terminale.
3. Viene salvato un file `.txt` nella stessa cartella dell'immagine con lo stesso nome.

## Formati supportati

`PNG`, `JPG/JPEG`, `BMP`, `TIFF/TIF`, `WEBP`
