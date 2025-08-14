SELECT sales_id, COUNT(*) AS duplicate_count
FROM {{ ref('fact_sales') }}
GROUP BY sales_id
HAVING COUNT(*) > 1