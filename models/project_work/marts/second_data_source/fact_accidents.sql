-- Fact table: Motor vehicle collisions
-- Grain: one row per ollision

-- Make sure you have access to staging and its grain
WITH stg_motor AS (
    SELECT * FROM {{ ref('stg_nyc_motor_vehicle_collisions') }}
),

-- All the dimensions in their own CTEs for easy reference
dim_date AS (
    SELECT * FROM {{ ref('dim_date') }}
),

dim_location AS (
    SELECT * FROM {{ ref('dim_location') }}
),

dim_vehicle AS (
    SELECT * FROM {{ ref('dim_vehicle') }}
),

dim_contributing_factor AS (
    SELECT * FROM {{ ref('dim_contributing_factor') }}
),

-- Build intiial CTE for fact table
fact AS (

    SELECT
        -- Fact's own surrogate key, from the grain (this is deduped in staging)
        {{ dbt_utils.generate_surrogate_key(['s.collision_id']) }} AS accident_key,
        -- Degenerate dimension (business identifier)
        d.date_key as accident_date_key,
        -- Always will have a location key
        l.location_key,
        
        -- Plus the data we're passing on right from staging -> fact table
        -- s.method_of_submission, -- don't have this data right now
        s.collision_id,
        cf.factor_key,
        v.vehicle_key,
        s.number_of_persons_injured AS number_person_injured,
        s.number_of_persons_killed AS number_person_killed,
        

    FROM stg_motor s

    -- Left joins because you want all the rows from staging in the fact rep'd, with key information from dimensions
    -- JOIN ON the items that make up the surrogate key in the dimension
    LEFT JOIN dim_date d
        ON CAST(s.crash_date AS DATE) = d.full_date


    -- IS NOT DISTINCT FROM used so that a NULL zip / council_district matches the dim row, NULL doesn't work with equal
    -- Could leave out the NULL exception stuff and make these = insead of IS NOT DISTINCT FROM
    LEFT JOIN dim_location l
        ON  s.borough          IS NOT DISTINCT FROM l.borough
        -- AND s.council_district IS NOT DISTINCT FROM l.council_district
        AND s.zip              IS NOT DISTINCT FROM l.zip
    
    ---- Not using this dimension, but an example if we were
    -- LEFT JOIN dim_request_channel rc 
    --     ON s.open_data_channel_type IS NOT DISTINCT FROM rc.open_data_channel_type
    --     AND s.agency IS NOT DISTINCT FROM rc.agency

    LEFT JOIN dim_contributing_factor cf
        ON  s.contributing_factor_vehicle_1 IS NOT DISTINCT FROM cf.contributing_problem

    LEFT JOIN dim_vehicle v
        ON  s.vehicle_type_code1 IS NOT DISTINCT FROM v.vehicle_type  
)

SELECT * FROM fact