-- Falha se alguma das 4 categorias do projeto tiver menos produtos que o mínimo,
-- ou se tiver sumido da base (contagem 0).

WITH counts AS (
    SELECT
        category_tag,
        COUNT(*) AS product_count
    FROM {{ source('raw', 'raw_data') }},
    UNNEST(categories_tags) AS category_tag
    WHERE category_tag IN (
        'en:yogurts',
        'en:breads',
        'en:breakfast-cereals',
        'en:milk-substitutes'
    )
    GROUP BY category_tag
),

expected AS (
    SELECT *
    FROM UNNEST([
        STRUCT('en:breads' AS category, 8000 AS min_products),
        STRUCT('en:yogurts', 5000),
        STRUCT('en:breakfast-cereals', 2800),
        STRUCT('en:milk-substitutes', 2300)
    ])
)

SELECT
    e.category,
    e.min_products,
    COALESCE(c.product_count, 0) AS product_count
FROM expected AS e
LEFT JOIN counts AS c
    ON e.category = c.category_tag
WHERE COALESCE(c.product_count, 0) < e.min_products
