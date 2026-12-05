-- Agency type dimension for DOT 311 service requests
-- Grain: one row per distinct agency abbreviation.

WITH stg_311 AS (
    SELECT * FROM {{ ref('stg_nyc_311_dot') }}
),

distinct_agency AS (
    SELECT DISTINCT
        agency AS agency_abr,
        agency_name
    FROM stg_311
    WHERE agency IS NOT NULL
),

dim_agency AS (
    SELECT
        {{ dbt_utils.generate_surrogate_key([
            'agency_abr'
        ]) }} AS agency_key,
        
        agency_name,
        agency_abr

    FROM distinct_agency
),

-- Null placeholder row to handle missing agency references safely
null_placeholder AS (
    SELECT
        '-1' AS agency_key,
        CAST(NULL AS STRING) AS agency_name,
        CAST(NULL AS STRING) AS agency_abr
)

SELECT * FROM dim_agency

UNION ALL

SELECT * FROM null_placeholder