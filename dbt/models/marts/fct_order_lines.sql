-- Grain: one row per order line on a non-test order.
-- Line discounted_total excludes order-level (cart-wide) discounts, so those are
-- allocated to lines in proportion to line value: net_line_revenue sums to order_subtotal.
with lines as (
    select
        l.*,
        sum(l.discounted_total) over (partition by l.order_id) as order_lines_discounted_total
    from {{ ref('stg_order_lines') }} l
)
select
    l.order_line_id,
    l.order_id,
    o.sales_date as order_date,
    coalesce(o.customer_id, 'GUEST') as customer_key,
    coalesce(l.variant_id, '-1') as variant_key,
    l.product_title_at_sale,
    l.variant_title_at_sale,
    o.is_cancelled,
    l.quantity,
    l.unit_price,
    l.original_total,
    l.total_discount as line_discount,
    l.discounted_total,
    cast(iff(l.order_lines_discounted_total = 0, 0,
        l.discounted_total * o.order_subtotal / l.order_lines_discounted_total)
        as number(18, 6)) as net_line_revenue,
    -- Approximate: today's unit cost, not cost at time of sale. NULL when cost unknown.
    l.quantity * p.current_unit_cost as estimated_line_cost
from lines l
join {{ ref('int_orders_with_lines') }} o on l.order_id = o.order_id
left join {{ ref('dim_products') }} p on coalesce(l.variant_id, '-1') = p.variant_key
