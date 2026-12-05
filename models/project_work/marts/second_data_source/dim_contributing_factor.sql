-- Contributing factors dimension for motor vehicle collisions
-- Grain: one row per distinct contributing factor

WITH motor_collisions AS (
    SELECT * FROM {{ ref('stg_nyc_motor_vehicle_collisions') }}
),

distinct_con_factors AS (

    SELECT DISTINCT contributing_factor_vehicle_1 AS contributing_problem FROM motor_collisions
    UNION DISTINCT
    SELECT DISTINCT contributing_factor_vehicle_2 AS contributing_problem FROM motor_collisions

),

dim_contri_factor AS (

    SELECT
        {{ dbt_utils.generate_surrogate_key([
            'contributing_problem'
        ]) }} AS factor_key,
        contributing_problem
    FROM distinct_con_factors
    WHERE contributing_problem IS NOT NULL

),

null_placeholder AS (

     SELECT
        '-1' AS factor_key,
        CAST(NULL AS STRING) AS contributing_problem
)

SELECT * FROM dim_contri_factor
UNION ALL
SELECT * FROM null_placeholder