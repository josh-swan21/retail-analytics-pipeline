-- Shopify owns unit cost on the inventory item; staging reads the copy on variants.
-- Fails if the two ever disagree, so the shortcut stays safe.
select v.variant_id
from {{ source('retail_core', 'variants') }} v
join {{ source('retail_core', 'inventory_items') }} i
    on v.inventory_item_id = i.inventory_item_id
where v.unit_cost is distinct from i.unit_cost
