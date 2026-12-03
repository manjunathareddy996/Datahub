{{ config(materialized='view') }}

-- Incremental stitch for SAT_COMMON_ADDRESS (HUB_LOCATION grain).
-- 5 code_branch sources + 8 KYC branches (6 KYC tables) using the stitch_incremental macro.
-- KYC branches were merged in from stitch_kyc_common_address so SAT_COMMON_ADDRESS reads ONE
-- stg2 (one row per LOCATION key per run) instead of a union of two stg2s.
-- KYC keys are content-hash keys (pipe-joined normalised address parts; no KYC table has an
-- address id). One row per INSTANCE: ckyc_personal_dtls feeds 3 branches (corres/juri/perm),
-- each its own HUB_LOCATION key. upper() kept on KYC columns to match the original values.
-- CAREOFNAME (KYC-only, always NULL, not in the sat payload) is dropped.
-- KYC sources are t6..t13 (former stitch_kyc_common_address aliases t0..t7).

{%- set sources = [
    {
        'model': 'stg_partner__azbj_address_extn',
        'alias': 't0',
        'key_column': 'add_id',
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'src': 'address_line6', 'tgt': 'address_line_2'},
            {'src': 'address_line7', 'tgt': 'address_line_3'},
            {'src': 'building_name', 'tgt': 'building_name'},
            {'src': 'residence_country', 'tgt': 'country_name'},
            {'src': 'door_no', 'tgt': 'door_number'},
            {'src': 'plot_street_no', 'tgt': 'street_name'}
        ],
        'source_tag': 'OPUS_PARTNER_AZBJ_ADDRESS_EXTN'
    },
    {
        'model': 'stg_partner__bjaz_clm_supp_extn',
        'alias': 't1',
        'key_column': 'billing_loc',
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'src': 'parent_co_add_line1', 'tgt': 'address_line_1'},
            {'src': 'parent_co_add_line2', 'tgt': 'address_line_2'},
            {'src': 'parent_co_add_line3', 'tgt': 'address_line_3'},
            {'src': 'country_code', 'tgt': 'country_code'},
            {'src': 'country', 'tgt': 'country_name'},
            {'src': 'billing_state', 'tgt': 'state_name'}
        ],
        'source_tag': 'OPUS_PARTNER_BJAZ_CLM_SUPP_EXTN'
    },
    {
        'model': 'stg_partner__bjaz_pincode',
        'alias': 't3',
        'key_column': 'pincode',
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'src': 'city', 'tgt': 'city'},
            {'src': 'status', 'tgt': 'postal_code'},
            {'src': 'state', 'tgt': 'state_name'}
        ],
        'source_tag': 'OPUS_PARTNER_BJAZ_PINCODE'
    },
    {
        'model': 'stg_partner__bjaz_pincode_master',
        'alias': 't4',
        'key_column': 'pincode',
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'src': 'city', 'tgt': 'city'},
            {'src': 'state', 'tgt': 'state_name'}
        ],
        'source_tag': 'OPUS_PARTNER_BJAZ_PINCODE_MASTER'
    },
    {
        'model': 'stg_partner__cp_addresses',
        'alias': 't5',
        'key_column': 'add_id',
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'src': 'address_line1', 'tgt': 'address_line_1'},
            {'src': 'address_line2', 'tgt': 'address_line_2'},
            {'src': 'address_line3', 'tgt': 'address_line_3'},
            {'src': 'country_code', 'tgt': 'country_code'},
            {'src': 'postcode', 'tgt': 'postal_code'}
        ],
        'source_tag': 'OPUS_PARTNER_CP_ADDRESSES'
    },
    {
        'model': 'stg_partner__bjaz_m_kyc_driving_licence',
        'alias': 't6',
        'key_column': "case when nullif(upper(trim(to_varchar(address))), '') is not null or nullif(upper(trim(to_varchar(state))), '') is not null or nullif(upper(trim(to_varchar(zip_code))), '') is not null then coalesce(nullif(upper(trim(to_varchar(address))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(state))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(zip_code))), ''), '') end",
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'src': "upper(address)", 'tgt': 'address_line_1'},
            {'src': "upper(zip_code)", 'tgt': 'postal_code'},
            {'src': "upper(state)", 'tgt': 'state_name'}
        ],
        'source_tag': 'OPUS_PARTNER_BJAZ_M_KYC_DRIVING_LICENCE'
    },
    {
        'model': 'stg_partner__bjaz_m_kyc_gstn',
        'alias': 't7',
        'key_column': "case when nullif(upper(trim(to_varchar(business_place))), '') is not null then coalesce(nullif(upper(trim(to_varchar(business_place))), ''), '') end",
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'src': "upper(business_place)", 'tgt': 'address_line_1'}
        ],
        'source_tag': 'OPUS_PARTNER_BJAZ_M_KYC_GSTN'
    },
    {
        'model': 'stg_partner__bjaz_m_kyc_voter',
        'alias': 't8',
        'key_column': "case when nullif(upper(trim(to_varchar(state))), '') is not null then coalesce(nullif(upper(trim(to_varchar(part_name))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(district))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(state))), ''), '') end",
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'src': "upper(state)", 'tgt': 'state_name'}
        ],
        'source_tag': 'OPUS_PARTNER_BJAZ_M_KYC_VOTER'
    },
    {
        'model': 'stg_partner__bjaz_t_ckyc_personal_dtls',
        'alias': 't9',
        'key_column': "case when nullif(upper(trim(to_varchar(corres_city))), '') is not null or nullif(upper(trim(to_varchar(corres_country))), '') is not null or nullif(upper(trim(to_varchar(corres_line1))), '') is not null or nullif(upper(trim(to_varchar(corres_line2))), '') is not null or nullif(upper(trim(to_varchar(corres_line3))), '') is not null or nullif(upper(trim(to_varchar(corres_pin))), '') is not null or nullif(upper(trim(to_varchar(corres_state))), '') is not null then coalesce(nullif(upper(trim(to_varchar(corres_line1))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(corres_line2))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(corres_line3))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(corres_city))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(corres_dist))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(corres_state))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(corres_pin))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(corres_country))), ''), '') end",
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'src': "upper(corres_line1)", 'tgt': 'address_line_1'},
            {'src': "upper(corres_line2)", 'tgt': 'address_line_2'},
            {'src': "upper(corres_line3)", 'tgt': 'address_line_3'},
            {'src': "upper(corres_city)", 'tgt': 'city'},
            {'src': "upper(corres_country)", 'tgt': 'country_name'},
            {'src': "upper(corres_pin)", 'tgt': 'postal_code'},
            {'src': "upper(corres_state)", 'tgt': 'state_name'}
        ],
        'source_tag': 'OPUS_PARTNER_BJAZ_T_CKYC_PERSONAL_DTLS'
    },
    {
        'model': 'stg_partner__bjaz_t_ckyc_personal_dtls',
        'alias': 't10',
        'key_column': "case when nullif(upper(trim(to_varchar(juri_city))), '') is not null or nullif(upper(trim(to_varchar(juri_country))), '') is not null or nullif(upper(trim(to_varchar(juri_line1))), '') is not null or nullif(upper(trim(to_varchar(juri_line2))), '') is not null or nullif(upper(trim(to_varchar(juri_line3))), '') is not null or nullif(upper(trim(to_varchar(juri_state))), '') is not null then coalesce(nullif(upper(trim(to_varchar(juri_line1))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(juri_line2))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(juri_line3))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(juri_city))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(juri_dist))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(juri_state))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(juri_country))), ''), '') end",
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'src': "upper(juri_line1)", 'tgt': 'address_line_1'},
            {'src': "upper(juri_line2)", 'tgt': 'address_line_2'},
            {'src': "upper(juri_line3)", 'tgt': 'address_line_3'},
            {'src': "upper(juri_city)", 'tgt': 'city'},
            {'src': "upper(juri_country)", 'tgt': 'country_name'},
            {'src': "upper(juri_state)", 'tgt': 'state_name'}
        ],
        'source_tag': 'OPUS_PARTNER_BJAZ_T_CKYC_PERSONAL_DTLS'
    },
    {
        'model': 'stg_partner__bjaz_t_ckyc_personal_dtls',
        'alias': 't11',
        'key_column': "case when nullif(upper(trim(to_varchar(perm_city))), '') is not null or nullif(upper(trim(to_varchar(perm_country))), '') is not null or nullif(upper(trim(to_varchar(perm_line1))), '') is not null or nullif(upper(trim(to_varchar(perm_line2))), '') is not null or nullif(upper(trim(to_varchar(perm_line3))), '') is not null or nullif(upper(trim(to_varchar(perm_pin))), '') is not null or nullif(upper(trim(to_varchar(perm_state))), '') is not null then coalesce(nullif(upper(trim(to_varchar(perm_line1))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(perm_line2))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(perm_line3))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(perm_city))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(perm_dist))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(perm_state))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(perm_pin))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(perm_country))), ''), '') end",
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'src': "upper(perm_line1)", 'tgt': 'address_line_1'},
            {'src': "upper(perm_line2)", 'tgt': 'address_line_2'},
            {'src': "upper(perm_line3)", 'tgt': 'address_line_3'},
            {'src': "upper(perm_city)", 'tgt': 'city'},
            {'src': "upper(perm_country)", 'tgt': 'country_name'},
            {'src': "upper(perm_pin)", 'tgt': 'postal_code'},
            {'src': "upper(perm_state)", 'tgt': 'state_name'}
        ],
        'source_tag': 'OPUS_PARTNER_BJAZ_T_CKYC_PERSONAL_DTLS'
    },
    {
        'model': 'stg_partner__bjaz_t_ekyc',
        'alias': 't12',
        'key_column': "case when nullif(upper(trim(to_varchar(country))), '') is not null or nullif(upper(trim(to_varchar(house_number))), '') is not null or nullif(upper(trim(to_varchar(pin_code))), '') is not null or nullif(upper(trim(to_varchar(state))), '') is not null or nullif(upper(trim(to_varchar(street))), '') is not null or nullif(upper(trim(to_varchar(vtc_name))), '') is not null then coalesce(nullif(upper(trim(to_varchar(house_number))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(street))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(landmark))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(location))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(post_office))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(sub_district))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(vtc_name))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(district))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(state))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(country))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(pin_code))), ''), '') end",
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'src': "upper(vtc_name)", 'tgt': 'city'},
            {'src': "upper(country)", 'tgt': 'country_name'},
            {'src': "upper(house_number)", 'tgt': 'door_number'},
            {'src': "upper(pin_code)", 'tgt': 'postal_code'},
            {'src': "upper(state)", 'tgt': 'state_name'},
            {'src': "upper(street)", 'tgt': 'street_name'}
        ],
        'source_tag': 'OPUS_PARTNER_BJAZ_T_EKYC'
    },
    {
        'model': 'stg_partner__bjaz_t_kyc_ocr',
        'alias': 't13',
        'key_column': "case when nullif(upper(trim(to_varchar(building))), '') is not null or nullif(upper(trim(to_varchar(country_code))), '') is not null or nullif(upper(trim(to_varchar(house_number))), '') is not null or nullif(upper(trim(to_varchar(pin_code))), '') is not null or nullif(upper(trim(to_varchar(state))), '') is not null or nullif(upper(trim(to_varchar(street))), '') is not null then coalesce(nullif(upper(trim(to_varchar(house_number))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(building))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(street))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(location))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(post_office))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(district))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(state))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(pin_code))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(country_code))), ''), '') end",
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'src': "upper(building)", 'tgt': 'building_name'},
            {'src': "upper(country_code)", 'tgt': 'country_code'},
            {'src': "upper(house_number)", 'tgt': 'door_number'},
            {'src': "upper(pin_code)", 'tgt': 'postal_code'},
            {'src': "upper(state)", 'tgt': 'state_name'},
            {'src': "upper(street)", 'tgt': 'street_name'}
        ],
        'source_tag': 'OPUS_PARTNER_BJAZ_T_KYC_OCR'
    }
] -%}

{%- set output_columns = ['address_line_1', 'address_line_2', 'address_line_3', 'building_name', 'city', 'country_code', 'country_name', 'door_number', 'postal_code', 'state_name', 'street_name'] -%}

{%- set coalesce_rules = {
    'address_line_1': ['t1', 't5', 't6', 't7', 't9', 't10', 't11'],
    'address_line_2': ['t0', 't1', 't5', 't9', 't10', 't11'],
    'address_line_3': ['t0', 't1', 't5', 't9', 't10', 't11'],
    'building_name': ['t0', 't13'],
    'city': ['t3', 't4', 't9', 't10', 't11', 't12'],
    'country_code': ['t1', 't5', 't13'],
    'country_name': ['t0', 't1', 't9', 't10', 't11', 't12'],
    'door_number': ['t0', 't12', 't13'],
    'postal_code': ['t3', 't5', 't6', 't9', 't11', 't12', 't13'],
    'state_name': ['t1', 't3', 't4', 't6', 't8', 't9', 't10', 't11', 't12', 't13'],
    'street_name': ['t0', 't12', 't13']
} %}

{{ stitch_incremental(
    sources=sources,
    output_columns=output_columns,
    coalesce_rules=coalesce_rules,
    unique_key='parent_bk',
    target_sat='sat_common_address'
) }}
