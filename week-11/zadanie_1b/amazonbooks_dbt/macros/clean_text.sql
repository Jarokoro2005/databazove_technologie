{% macro clean_text(expression) -%}
TRIM(REGEXP_REPLACE(REPLACE({{ expression }}, CHR(160), ' '), '[[:space:]]+', ' ', 'g'))
{%- endmacro %}
