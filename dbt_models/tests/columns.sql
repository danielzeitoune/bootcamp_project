-- Falha se alguma coluna de que o projeto depende não existir na tabela raw.
-- Mostra o nome de cada coluna que faltou.

WITH expected AS (
    SELECT column_name
    FROM UNNEST([
        'code',
        'product_name',
        'categories_tags',
        'countries_tags',
        'nutriscore_score',
        'nutriscore_grade',
        'nutriments',
        'nova_group'
    ]) AS column_name
),

actual AS (
    SELECT column_name
    FROM `{{ source('raw', 'raw_data').database }}.{{ source('raw', 'raw_data').schema }}.INFORMATION_SCHEMA.COLUMNS`
    WHERE table_name = '{{ source('raw', 'raw_data').identifier }}'
)

SELECT e.column_name
FROM expected AS e
LEFT JOIN actual AS a
    ON e.column_name = a.column_name
WHERE a.column_name IS NULL
