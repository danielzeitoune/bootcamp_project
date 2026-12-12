import os
import duckdb

HF_PATH = "hf://datasets/openfoodfacts/product-database/food.parquet"

def extract_us_products(output_path: str) -> str:
    """
    Lê o food.parquet direto do Hugging Face, filtra produtos dos EUA
    e grava em output_path só as colunas usadas pelo dbt.
    Retorna o caminho do arquivo gravado.
    """
    con = duckdb.connect()
    con.execute(f'''
        COPY(
            SELECT
                code,
                product_name,
                nutriments,
                nutriscore_score,
                nutriscore_grade,
                nova_group,
                categories_tags,
                countries_tags,
                last_modified_t
            FROM '{HF_PATH}'
            WHERE list_contains(countries_tags, 'en:united-states')
        )
        TO '{output_path}' (FORMAT parquet, COMPRESSION zstd)
    ''')

    con.close()
    return output_path

if __name__ == "__main__":
    path = extract_us_products("data/food_us.parquet")
    print(f"Arquivo gravado em: {path}")
