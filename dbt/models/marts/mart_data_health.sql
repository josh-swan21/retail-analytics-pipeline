-- Grain: one row per dbt build. Feeds the Power BI data-health card so a wiped or
-- partial load is visible to report readers instead of silently showing low numbers.
with orders as (
    select count(*) as order_rows, max(order_date) as data_through_date,
           sum(order_subtotal) as order_subtotal
    from {{ ref('fct_orders') }}
),
lines as (
    select count(*) as order_line_rows, sum(net_line_revenue) as net_line_revenue
    from {{ ref('fct_order_lines') }}
)
select
    convert_timezone('America/Chicago', current_timestamp())::timestamp_ntz as built_at_chicago,
    o.data_through_date,
    o.order_rows,
    l.order_line_rows,
    (select count(*) from {{ ref('dim_products') }}) as product_rows,
    (select count(*) from {{ ref('dim_customers') }}) as customer_rows,
    o.order_rows > 0 and l.order_line_rows > 0 as facts_populated,
    abs(o.order_subtotal - l.net_line_revenue) <= 0.01 as lines_reconcile_to_orders
from orders o
cross join lines l
