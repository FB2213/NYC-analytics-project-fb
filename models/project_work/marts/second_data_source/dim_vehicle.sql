-- Vehicle type dimension for NYPD motor vehicle collisions
-- Grain: one row per distinct vehicle 

WITH stg_motor_collisions AS (
    SELECT * FROM {{ ref('stg_nyc_motor_vehicle_collisions') }}
),

distinct_vehicles AS (

    SELECT DISTINCT vehicle_type_code1 AS vehicle_type FROM stg_motor_collisions
    UNION DISTINCT
    SELECT DISTINCT vehicle_type_code2 AS vehicle_type FROM stg_motor_collisions
    UNION DISTINCT
    SELECT DISTINCT vehicle_type_code3 AS vehicle_type FROM stg_motor_collisions
    UNION DISTINCT
    SELECT DISTINCT vehicle_type_code4 AS vehicle_type FROM stg_motor_collisions
    UNION DISTINCT
    SELECT DISTINCT vehicle_type_code5 AS vehicle_type FROM stg_motor_collisions

),

dim_vehicle AS (

    SELECT
        {{ dbt_utils.generate_surrogate_key([
            'vehicle_type'
        ]) }} AS vehicle_key,
        vehicle_type
    FROM distinct_vehicles
    WHERE vehicle_type IS NOT NULL

),

null_placeholder AS (

     SELECT
        '-1' AS vehicle_key,
        CAST(NULL AS STRING) AS vehicle_type
)

SELECT * FROM dim_vehicle
UNION ALL
SELECT * FROM null_placeholder