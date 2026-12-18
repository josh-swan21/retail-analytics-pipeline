-- Grain: one row per calendar day, full years covering every order date.
-- Contiguous full years are required for Power BI time intelligence (YTD, YoY).
with bounds as (
    select
        date_trunc('year', min(sales_date)) as start_date,
        last_day(max(sales_date), 'year') as end_date
    from {{ ref('int_orders_with_lines') }}
),
spine as (
    select dateadd(day, seq4(), b.start_date) as date_day, b.end_date
    from bounds b, table(generator(rowcount => 5000))
)
select
    date_day,
    year(date_day) as year,
    quarter(date_day) as quarter_number,
    'Q' || quarter(date_day) as quarter_name,
    month(date_day) as month_number,
    monthname(date_day) as month_short,
    date_trunc('month', date_day) as month_start,
    to_char(date_day, 'YYYY-MM') as year_month,
    weekofyear(date_day) as week_of_year,
    dayofweekiso(date_day) as weekday_number,
    dayname(date_day) as weekday_short,
    dayofweekiso(date_day) in (6, 7) as is_weekend
from spine
where date_day <= end_date
