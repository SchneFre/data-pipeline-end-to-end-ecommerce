SELECT *
FROM {{ ref('fact_sales') }}
WHERE TOTAL_SALES_AMOUNT <= 0