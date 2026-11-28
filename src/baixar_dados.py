"""Baixa os 9 CSVs públicos do Olist (repositório oficial no GitHub) para data/raw/."""
from pathlib import Path
from urllib.request import urlretrieve

BASE = "https://raw.githubusercontent.com/olist/work-at-olist-data/master/datasets/"
ARQUIVOS = [f"olist_{t}_dataset.csv" for t in (
    "customers", "geolocation", "order_items", "order_payments",
    "order_reviews", "orders", "products", "sellers")] + ["product_category_name_translation.csv"]

destino = Path(__file__).resolve().parents[1] / "data" / "raw"
destino.mkdir(parents=True, exist_ok=True)
for nome in ARQUIVOS:
    if not (destino / nome).exists():
        print("baixando", nome)
        urlretrieve(BASE + nome, destino / nome)
print("pronto:", destino)
