-- Allocated line revenue must sum to each order's subtotal, and every order must have lines.
-- Catches fanout in the line fact, dropped lines and allocation bugs.
with line_totals as (
    select order_id, sum(net_line_revenue) as net_line_revenue
    from {{ ref('fct_order_lines') }}
    group by order_id
)
select o.order_id
from {{ ref('fct_orders') }} o
full outer join line_totals l on o.order_id = l.order_id
where o.order_id is null
   or l.order_id is null
   or abs(o.order_subtotal - l.net_line_revenue) > 0.01
