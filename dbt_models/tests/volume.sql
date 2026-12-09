select * from
(select COUNT(*) AS volume
from {{ source('raw','raw_data') }})
where volume < 900000
