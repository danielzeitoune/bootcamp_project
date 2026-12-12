WITH products AS (
    SELECT
        *,
        COALESCE(nutriscore_grade IN ('a', 'b', 'c', 'd', 'e'), FALSE) AS is_ranked
    FROM {{ ref("int_products") }}
)

SELECT
    *,
    CASE
        WHEN is_ranked THEN ROW_NUMBER() OVER (
            PARTITION BY main_category, is_ranked
            ORDER BY
                nutriscore_grade ASC,
                nutriscore_score ASC,
                sugars_100g      ASC NULLS LAST,
                salt_100g        ASC NULLS LAST,
                fat_100g         ASC NULLS LAST,
                code             ASC
        )
    END AS category_rank
FROM products
