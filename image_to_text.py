import subprocess
from typing import List
import pytesseract
from PIL import Image
from pathlib import Path
import os

pytesseract.pytesseract.tesseract_cmd = r"C:\Program Files\Tesseract-OCR\tesseract.exe"
os.environ["TESSDATA_PREFIX"] = str(Path.home() / "tessdata")


def select_images() -> List[Path]:
    ps_script = """
Add-Type -AssemblyName System.Windows.Forms
$dialog = New-Object System.Windows.Forms.OpenFileDialog
$dialog.Multiselect = $true
$dialog.Title = "Seleziona una o piu immagini"
$dialog.Filter = "Immagini|*.png;*.jpg;*.jpeg;*.bmp;*.tiff;*.tif;*.webp|Tutti i file|*.*"
if ($dialog.ShowDialog() -eq 'OK') {
    $dialog.FileNames -join '|'
}
"""
    result = subprocess.run(
        ["powershell", "-WindowStyle", "Hidden", "-Command", ps_script],
        capture_output=True,
        text=True,
    )
    output = result.stdout.strip()
    if not output:
        return []
    return [Path(p) for p in output.split("|")]


def extract_text(image_path: Path) -> str:
    image = Image.open(image_path)
    # Prova prima in italiano+inglese, fallback su solo inglese
    try:
        text = pytesseract.image_to_string(image, lang="ita+eng")
    except pytesseract.TesseractError:
        text = pytesseract.image_to_string(image)
    return text.strip()


def main():
    print("=== Image to Text ===")

    image_paths = select_images()
    if not image_paths:
        print("Nessuna immagine selezionata. Uscita.")
        return

    all_texts = []

    for image_path in image_paths:
        print(f"\nElaborazione: {image_path.name}")
        text = extract_text(image_path)
        if text:
            print(f"  Testo estratto ({len(text)} caratteri)")
            all_texts.append(f"=== {image_path.name} ===\n{text}")
        else:
            print("  Nessun testo rilevato.")

    if not all_texts:
        print("\nNessun testo rilevato in nessuna immagine.")
        return

    combined = "\n\n".join(all_texts)

    # Salva nella cartella della prima immagine
    output_path = image_paths[0].parent / "output.txt"
    output_path.write_text(combined, encoding="utf-8")

    print(f"\n--- Testo estratto ---\n{combined}\n----------------------")
    print(f"\nFile salvato: {output_path}")


if __name__ == "__main__":
    main()
