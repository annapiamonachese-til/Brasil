select
    product_id,
    product_category_name_pt,
    product_category_name_english,
    -- Sostituisci i vecchi calcoli/coalesce con questi blindati a 0:
    coalesce(product_name_length, 0) as product_name_length,
    coalesce(product_description_length, 0) as product_description_length,
    coalesce(product_photos_quantity, 0) as product_photos_quantity,
    coalesce(product_weight_g, 0) as product_weight_g,
    coalesce(product_length_cm, 0) as product_length_cm,
    coalesce(product_height_cm, 0) as product_height_cm,
    coalesce(product_width_cm, 0) as product_width_cm
from {{ ref('stg_products') }} -- o la tua tabella di staging dei prodotti