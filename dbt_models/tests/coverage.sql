with products as (SELECT
  code,
  EXISTS (
    SELECT 1
    FROM UNNEST(nutriments) AS n
    WHERE n.name = 'sugars' AND n.`100g` IS NOT NULL
  ) AS has_sugars,
  EXISTS (
    SELECT 1
    FROM UNNEST(nutriments) AS n
    WHERE n.name = 'salt' AND n.`100g` IS NOT NULL
  ) AS has_salt,
  EXISTS (
    SELECT 1
    FROM UNNEST(nutriments) AS n
    WHERE n.name = 'fat' AND n.`100g` IS NOT NULL
  ) AS has_fat

FROM {{ source('raw','raw_data') }}),

coverage as(select
       COUNTIF(has_sugars AND has_salt AND has_fat)/COUNT(*) AS rate
from products)

select * from coverage
where coverage.rate < 0.70
