with products as (

    select * from {{ ref('stg_products') }}

),

translation as (

    select * from {{ ref('category_translation') }}

),

final as (

    select
        products.product_id,
        coalesce(products.category_name_pt, 'unknown')      as category_name_pt,
        coalesce(translation.category_name_en, 'unknown')   as category_name_en,
        products.name_length,
        products.description_length,
        products.photos_count,
        products.weight_g,
        products.length_cm,
        products.height_cm,
        products.width_cm,
        products.length_cm * products.height_cm * products.width_cm
                                                            as volume_cm3
    from products
    left join translation
        on products.category_name_pt = translation.category_name_pt

)

select * from final