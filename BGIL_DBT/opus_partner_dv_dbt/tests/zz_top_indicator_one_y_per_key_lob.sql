{#- TEMPORARY. Fails (returns rows) if any PARTY_HKEY+LOB does not have exactly one 'Y'. -#}
select PARTY_HKEY,
       split_part(RECORD_SOURCE,'_',1) || '_' || split_part(RECORD_SOURCE,'_',2) as LOB,
       count_if(TOP_INDICATOR = 'Y') as y_count
from {{ ref('zz_sat_top_indicator_test') }}
group by 1, 2
having y_count <> 1
