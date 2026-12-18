-- Grain: one row per variant, plus one 'Unknown product' member for order lines
-- whose variant no longer exists (removed or custom items), so visuals never show (Blank).
select
    v.variant_id as variant_key,
    v.product_id,
    p.product_title,
    v.variant_title,
    v.sku,
    coalesce(p.vendor, 'Unknown') as vendor,
    coalesce(p.product_type, 'Uncategorized') as product_type,
    p.product_status,
    v.current_price,
    v.current_unit_cost
from {{ ref('stg_variants') }} v
join {{ ref('stg_products') }} p on v.product_id = p.product_id

union all

select
    '-1', null, 'Unknown product', null, null,
    'Unknown', 'Uncategorized', null, null, null
