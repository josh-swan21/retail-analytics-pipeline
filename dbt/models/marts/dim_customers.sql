-- Grain: one row per customer seen on a non-test order, plus a 'Guest' member.
-- Built from orders only: no names, emails or phones ever enter the model.
-- Attributes describe the whole snapshot (lifetime), not a filtered period.
with customer_orders as (
    select
        customer_id,
        min(sales_date) as first_order_date,
        max(sales_date) as last_order_date,
        count(*) as lifetime_order_count
    from {{ ref('int_orders_with_lines') }}
    where customer_id is not null
    group by customer_id
)
select
    customer_id as customer_key,
    first_order_date,
    last_order_date,
    lifetime_order_count,
    lifetime_order_count > 1 as is_repeat_customer,
    iff(lifetime_order_count > 1, 'Repeat', 'One-time') as customer_type
from customer_orders

union all

select 'GUEST', null, null, null, false, 'Guest'
