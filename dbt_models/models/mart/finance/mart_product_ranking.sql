SELECT
    *,
    ROW_NUMBER() OVER (
        PARTITION BY main_category
        ORDER BY
            nutriscore_grade ASC,
            nutriscore_score ASC,
            sugars_100g      ASC NULLS LAST,
            salt_100g        ASC NULLS LAST,
            fat_100g         ASC NULLS LAST,
            code             ASC
    ) AS category_rank
FROM {{ ref("int_products") }}
WHERE nutriscore_grade IN ('a', 'b', 'c', 'd', 'e')
