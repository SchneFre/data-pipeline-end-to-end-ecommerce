-- models/marts/daily_sales_dashboard.sql
{{
    config(
        materialized='table',
        tags=['anonymized', 'analytics_safe']
    )
}}


with joined_customers AS(
    SELECT f.sales_id,
        f.customer_id,
        f.product_id,
        f.payment_id,
        f.time_id,
        f.order_date,
        f.quantity,
        f.price_unit,
        f.total_sales_amount,
        f.order_status,
        c.customer_type,
        p.category
    FROM {{ref("fact_sales")}} as f
    JOIN {{ref("dim_customers")}} as c 
        ON c.customer_id = f.customer_id
    JOIN {{ref("dim_products")}} as p
        ON f.product_id = p.product_id

),

grouped_data AS (
    SELECT 
        -- sales_id,
        -- customer_id,
        DATE(order_date) as order_date,
        TO_CHAR(order_date, 'DY') as day_of_week,
        -- product_id,
        -- payment_id,
        -- customer_type,
        -- category as product_category,
        -- t.time_id,
        -- s.order_date,
        COUNT(*) as number_of_orders,
        SUM(total_sales_amount) as total_revenue,
        AVG(total_sales_amount) as avg_order_value,
        SUM(quantity) as total_quantity,
        COUNT(DISTINCT(customer_id)) as unique_customers_per_day
        -- order_status
    FROM joined_customers
    GROUP BY order_date

)

SELECT *
FROM grouped_data