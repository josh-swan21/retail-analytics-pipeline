select 
    order_line_id, 
    order_id,
    product_id,
    variant_id,
    title as product_title_at_sale,
    variant_title as variant_title_at_sale, 
    quantity, 
    unit_price,
    original_total,
    discounted_total,
    total_discount
from {{ source('retail_core', 'order_lines') }}
