{% macro days_between(start_column, end_column) %}
    {{ dbt.datediff(start_column, end_column, 'day') }}
{% endmacro %}