{% macro generate_schema_name(custom_schema_name, node) -%}

    {%- set default_schema = target.schema -%}
    
    {# Se viene specificato un custom schema (es. staging, core), usa quello direttamente #}
    {%- if custom_schema_name is not none -%}

        {{ custom_schema_name | trim }}

    {# Altrimenti, se non c'è un custom schema, usa lo schema di default del target #}
    {%- else -%}

        {{ default_schema }}

    {%- endif -%}

{%- endmacro %}