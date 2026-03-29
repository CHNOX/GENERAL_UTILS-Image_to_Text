import tkinter as tk
from tkinter import filedialog, messagebox
import pytesseract
from PIL import Image
from pathlib import Path
from typing import Optional
import os

pytesseract.pytesseract.tesseract_cmd = r"C:\Program Files\Tesseract-OCR\tesseract.exe"
os.environ["TESSDATA_PREFIX"] = str(Path.home() / "tessdata")


def select_image() -> Optional[Path]:
    root = tk.Tk()
    root.withdraw()
    file_path = filedialog.askopenfilename(
        title="Seleziona un'immagine",
        filetypes=[
            ("Immagini", "*.png *.jpg *.jpeg *.bmp *.tiff *.tif *.webp"),
            ("Tutti i file", "*.*"),
        ],
    )
    root.destroy()
    return Path(file_path) if file_path else None


def extract_text(image_path: Path) -> str:
    image = Image.open(image_path)
    # Prova prima in italiano+inglese, fallback su solo inglese
    try:
        text = pytesseract.image_to_string(image, lang="ita+eng")
    except pytesseract.TesseractError:
        text = pytesseract.image_to_string(image)
    return text.strip()


def save_text(text: str, image_path: Path) -> Path:
    output_path = image_path.with_suffix(".txt")
    output_path.write_text(text, encoding="utf-8")
    return output_path


def main():
    print("=== Image to Text ===")

    image_path = select_image()
    if not image_path:
        print("Nessuna immagine selezionata. Uscita.")
        return

    print(f"Immagine selezionata: {image_path}")
    print("Estrazione testo in corso...")

    text = extract_text(image_path)

    if not text:
        print("Nessun testo rilevato nell'immagine.")
        return

    output_path = save_text(text, image_path)
    print(f"\n--- Testo estratto ---\n{text}\n----------------------")
    print(f"\nFile salvato: {output_path}")


if __name__ == "__main__":
    main()
