-- Grain: one row per Shopify product. Blank product types arrive as NULL.
select
    product_id,
    title as product_title,
    vendor,
    product_type,
    status as product_status
from {{ source('retail_core', 'products') }}
