{% test unique_combination_of_columns(model, columns) %}
-- Fails with one row per duplicated key. Used for compound grains (no dbt_utils in this project).
SELECT {{ columns | join(', ') }}, COUNT(*) AS n
FROM {{ model }}
GROUP BY {{ columns | join(', ') }}
HAVING COUNT(*) > 1
{% endtest %}
