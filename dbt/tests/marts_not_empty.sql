-- Fails the build if any mart Power BI reads is empty (e.g. a source table was wiped).
-- Because marts are tables, a failure here leaves yesterday's data in place for the report.
select 'fct_orders' as mart from (select count(*) n from {{ ref('fct_orders') }}) where n = 0
union all
select 'fct_order_lines' from (select count(*) n from {{ ref('fct_order_lines') }}) where n = 0
union all
select 'dim_products' from (select count(*) n from {{ ref('dim_products') }}) where n <= 1
union all
select 'dim_customers' from (select count(*) n from {{ ref('dim_customers') }}) where n <= 1
