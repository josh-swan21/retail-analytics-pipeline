-- Grain: one row per variant. unit_cost is the current cost, not the cost at time of sale.
select
    variant_id,
    product_id,
    title as variant_title,
    sku,
    price as current_price,
    unit_cost as current_unit_cost
from {{ source('retail_core', 'variants') }}
