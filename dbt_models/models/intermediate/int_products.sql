SELECT  code,
        product_name,
        sugars_100g,
        salt_100g,
        fat_100g,
        nutriscore_score,
        nutriscore_grade,
        nova_group,
        main_category,
        categories_tags
    FROM {{ ref("stg_products") }},
    UNNEST(categories_tags) AS main_category
    WHERE 1=1
    and main_category IN (
        'en:yogurts',
        'en:breads',
        'en:breakfast-cereals',
        'en:milk-substitutes')
    QUALIFY count(*) OVER (
    PARTITION BY code) = 1
