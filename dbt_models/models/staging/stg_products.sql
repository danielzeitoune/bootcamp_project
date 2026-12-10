SELECT
    code,
    (
        SELECT p.text
        FROM UNNEST(product_name) AS p
        WHERE p.lang = 'main'
        LIMIT 1
    ) AS product_name,
    (
        SELECT n.`100g`
        FROM UNNEST(nutriments) AS n
        WHERE n.name = 'sugars'
        LIMIT 1
    ) AS sugars_100g,
    (
        SELECT n.`100g`
        FROM UNNEST(nutriments) AS n
        WHERE n.name = 'salt'
        LIMIT 1
    ) AS salt_100g,
    (
        SELECT n.`100g`
        FROM UNNEST(nutriments) AS n
        WHERE n.name = 'fat'
        LIMIT 1
    ) AS fat_100g,
    nutriscore_score,
    nutriscore_grade,
    nova_group,
    categories_tags
FROM {{ source('raw', 'raw_data') }}
QUALIFY ROW_NUMBER() OVER (
    PARTITION BY code
    ORDER BY last_modified_t DESC
) = 1
