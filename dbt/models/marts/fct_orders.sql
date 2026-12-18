-- Grain: one row per non-test order. Order-level money (shipping, tax, totals) lives here only.
select
    order_id,
    sales_date as order_date,
    coalesce(customer_id, 'GUEST') as customer_key,
    financial_status,
    fulfillment_status,
    is_cancelled,
    financial_status in ('PAID', 'PARTIALLY_REFUNDED') and not is_cancelled as is_completed,
    units_ordered,
    order_line_count,
    order_subtotal,
    order_discounts_total,
    order_shipping_total,
    order_shipping_discount,
    order_total_tax,
    order_total_duties,
    order_total
from {{ ref('int_orders_with_lines') }}
