{#-- Satellite payload columns that must land as TIMESTAMP_NTZ (not VARCHAR).
     Read by sat_multi_source / ma_sat_multi_source, which otherwise cast every payload
     column to VARCHAR for UNION ALL type agreement. Plain CAST is used on purpose:
     no TRY_TO_* anywhere, so an unparseable value fails the run instead of becoming NULL. --#}
{% macro timestamp_payload_columns() %}
{{ return({
    'SAT_AUG_COVERAGE_DEFINITION': ['EFFECTIVE_DATE'],
    'SAT_AUG_RISK_PERSON_INSURED': ['DATE_OF_BIRTH'],
    'SAT_FIN_RECEIPT': ['INSTRUMENT_DATE'],
    'SAT_PARTY_IDENTITY': ['DATE_OF_BIRTH'],
    'SAT_POLICY_HEADER': ['COVER_NOTE_DATE', 'ISSUE_DATE', 'RISK_EXPIRY_DATE', 'RISK_INCEPTION_DATE'],
    'SAT_RISK_PERSON_TRAVEL': ['TRIP_END_DATE', 'TRIP_START_DATE']
}) }}
{% endmacro %}
