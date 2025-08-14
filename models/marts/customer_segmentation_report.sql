-- models/marts/customer_segmentation_report.sql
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
        c.customer_status,
        p.category
    FROM {{ref("fact_sales")}} as f
    JOIN {{ref("dim_customers")}} as c 
        ON c.customer_id = f.customer_id
    JOIN {{ref("dim_products")}} as p
        ON f.product_id = p.product_id

),
customer_orders AS (
    SELECT        
        customer_id,
        customer_type,
        customer_status,
        COUNT(*) AS total_orders,
        SUM(total_sales_amount) AS total_revenue,
        -- calculate average days between orders
        CASE 
            WHEN COUNT(*) > 1 THEN DATEDIFF(day, MIN(order_date), MAX(order_date)) / (COUNT(*) - 1)
            ELSE NULL
        END AS days_between_orders
    FROM joined_customers
    GROUP BY customer_type, customer_status, customer_id
),
customer_metrics AS (
    SELECT
        customer_type, customer_status,
        AVG(days_between_orders) as avg_days_between_orders ,
        AVG(total_revenue) AS avg_customer_lifetime_value,
        AVG(total_orders) AS avg_orders_per_customer
    FROM customer_orders
    GROUP BY customer_type, customer_status
)


SELECT *
FROM customer_metrics

