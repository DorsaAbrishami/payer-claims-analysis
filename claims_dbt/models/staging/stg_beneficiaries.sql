SELECT *
FROM {{ source('claims', 'beneficiaries') }}