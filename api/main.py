from fastapi import FastAPI, HTTPException
from google.cloud import bigquery

app = FastAPI()
client = bigquery.Client(location="southamerica-east1")

MART = "`wagon-bootcamp-0901.healthier_swap_processed.mart_product_ranking`"

PRODUCT_QUERY = f"""
SELECT
    code, product_name, main_category, nutriscore_grade, is_ranked,
    category_rank, sugars_100g, fat_100g, salt_100g, nova_group
FROM {MART}
WHERE code = @barcode
"""

SWAP_QUERY = f"""
WITH product AS (
    SELECT
        code, product_name, main_category, category_rank, nutriscore_grade,
        categories_tags, is_ranked, sugars_100g, fat_100g, salt_100g, nova_group
    FROM {MART}
    WHERE code = @barcode
),

candidates AS (
    SELECT
        c.code, c.product_name, c.category_rank, c.nutriscore_grade,
        c.sugars_100g, c.fat_100g, c.salt_100g, c.nova_group,
        (
            SELECT COUNT(*)
            FROM UNNEST(c.categories_tags) AS tag
            WHERE tag IN UNNEST(p.categories_tags)
        ) AS shared_tags
    FROM {MART} AS c
    CROSS JOIN product AS p
    WHERE c.main_category = p.main_category
      AND c.is_ranked
      AND (NOT p.is_ranked OR c.nutriscore_grade < p.nutriscore_grade)
)

SELECT *
FROM candidates
ORDER BY shared_tags DESC, category_rank ASC
LIMIT 3
"""


@app.get("/health")
def health():
    return {"status": "ok"}


@app.get("/swap")
@app.get("/swap")
def swap(barcode: str):
    job_config = bigquery.QueryJobConfig(
        query_parameters=[
            bigquery.ScalarQueryParameter("barcode", "STRING", barcode),
        ]
    )

    # 1. busca o produto
    products = list(client.query(PRODUCT_QUERY, job_config=job_config).result())

    # 2. não existe -> 404
    if not products:
        raise HTTPException(status_code=404, detail="Product not found")

    product = dict(products[0])

    # 3. busca as trocas
    rows = client.query(SWAP_QUERY, job_config=job_config).result()
    swaps = [dict(row) for row in rows]

    # 4. explica a resposta
    if not product["is_ranked"]:
        message = (
            "This product has no Nutri-Score, so it cannot be compared. "
            "Showing the most similar ranked products in its category."
        )
    elif not swaps:
        message = "This product is already one of the healthiest choices in its category."
    else:
        message = "Healthier alternatives in the same category, most similar first."

    return {"product": product, "message": message, "swaps": swaps}
