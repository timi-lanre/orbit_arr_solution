{% snapshot snap_accounts %}
{{
    config(
        target_schema='snapshots',
        unique_key='account_id',
        strategy='check',
        check_cols=['parent_account_id', 'account_name'],
    )
}}
select * from {{ ref('accounts') }}
{% endsnapshot %}