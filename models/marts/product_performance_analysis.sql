-- models/marts/product_performance_analysis.sql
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
        -- DATE(order_date) as order_date,
        -- TO_CHAR(order_date, 'DY') as day_of_week,
        -- product_id,
        -- payment_id,
        -- customer_type,
        -- EXTRACT(YEAR FROM order_date) AS sales_year,
        -- EXTRACT(MONTH FROM order_date) AS sales_month,
        date_trunc('month', order_date) as sales_month,
        category as product_category,
        -- t.time_id,
        -- s.order_date,
        COUNT(*) as number_of_orders,
        SUM(total_sales_amount) as total_revenue,
        ROUND(AVG(price_unit), 2) as avg_price_per_unit,
        SUM(quantity) as total_quantity,
        COUNT(DISTINCT(customer_id)) as unique_customers_per_day
        -- order_status
    FROM joined_customers
    GROUP BY date_trunc('month', order_date), product_category

),
time_trends AS (
    SELECT
        gd.*,
        LAG(number_of_orders) OVER (PARTITION BY product_category ORDER BY sales_month) AS prev_month_orders,
        LAG(total_revenue) OVER (PARTITION BY product_category ORDER BY sales_month) AS prev_month_revenue,
        ROUND(
            ((number_of_orders - LAG(number_of_orders) OVER (PARTITION BY product_category ORDER BY sales_month))
            / NULLIF(LAG(number_of_orders) OVER (PARTITION BY product_category ORDER BY sales_month), 0)) * 100, 2
        ) AS orders_mom_change_pct,
        ROUND(
            ((total_revenue - LAG(total_revenue) OVER (PARTITION BY product_category ORDER BY sales_month))
            / NULLIF(LAG(total_revenue) OVER (PARTITION BY product_category ORDER BY sales_month), 0)) * 100, 2
        ) AS revenue_mom_change_pct
    FROM grouped_data gd
)

SELECT *
FROM time_trends
ORDER BY sales_month, product_category