"""Pripravi UTF-8 kopiu books.csv bez zmeny povodneho zdrojoveho suboru."""
from pathlib import Path
import csv
import io

root = Path(__file__).resolve().parent
source = root / 'data' / 'books.csv'
raw = source.read_bytes()
text = raw.decode('utf-8-sig', errors='surrogateescape')
repaired = sum(0xDC80 <= ord(c) <= 0xDCFF for c in text)
# Platne UTF-8 sekvencie zachovame. Iba samostatne neplatne bajty dekodujeme vo Windows-1252.
text = ''.join(bytes([ord(c) - 0xDC00]).decode('cp1252')
               if 0xDC80 <= ord(c) <= 0xDCFF else c for c in text)
rows = list(csv.reader(io.StringIO(text)))
assert rows[0] == ['ISBN', 'Title', 'Author', 'Year', 'Publisher']
assert all(len(row) == 5 for row in rows), 'Nespravny pocet stlpcov v CSV.'
destination = root / 'prepared' / 'books.csv'
destination.parent.mkdir(exist_ok=True)
destination.write_text(text, encoding='utf-8', newline='')
print(f'Pripravene knihy: {len(rows) - 1}; opravene neplatne bajty: {repaired}.')
