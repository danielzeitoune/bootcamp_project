import os
import duckdb

HF_PATH = "hf://datasets/openfoodfacts/product-database/food.parquet"

def extract_us_products(output_path: str) -> str:
    """
    Lê o food.parquet direto do Hugging Face, filtra produtos dos EUA
    (todas as categorias, todas as colunas) e grava em output_path.
    Retorna o caminho do arquivo gravado.
    """
    con = duckdb.connect()
    con.execute(f'''
        COPY(
            SELECT * FROM '{HF_PATH}'
            WHERE list_contains(countries_tags, 'en:united-states')
        )
        TO '{output_path}' (FORMAT parquet, COMPRESSION zstd)
    ''')

    con.close()
    return output_path


if __name__ == "__main__":
    path = extract_us_products("data/food_us.parquet")
    print(f"Arquivo gravado em: {path}")
