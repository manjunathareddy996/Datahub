{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for LNK_ROLE_PROVIDER_MP (Maximus Partner), PARTY grain.
-- Plain SQL (sources / output_columns / coalesce_rules as in the old stitch views): no custom macro, no watermark.
--   * each source contributes its LATEST row per key (by ldts_column), read from the whole source every run;
--   * every key seen in any source is kept (all_keys), each source is LEFT JOINed on it;
--   * each output column = COALESCE over the aliases in coalesce_rules, in that order (first listed = top
--     priority = the old union / satfeed order);
--   * record_source = source TABLE NAME(S) only of the sources that have a row for the key;
--     load_datetime = max of their ldts (never current_timestamp). RECORD_SOURCE is not hashed in stg2.
-- Output feeds stg2_mp__lnk_role_provider, the single source_model of sat_lnk_role_provider_mp.
{%- set sources = [
    {
        'model': 'stg_mp__pd_prop_sp_pv',
        'alias': 't0',
        'key_expr': 'bagic_employee_code',
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': '(deempanel_date)::timestamp_ntz', 'tgt': 'deempanelmentdate', 'cast': None},
            {'expr': '(delisted_date)::timestamp_ntz', 'tgt': 'delistingdate', 'cast': None},
            {'expr': 'delisted', 'tgt': 'delistingindicator', 'cast': None},
            {'expr': '(empanel_date)::timestamp_ntz', 'tgt': 'empanelment_date', 'cast': None},
            {'expr': '(evaluation_date)::timestamp_ntz', 'tgt': 'evaluationdate', 'cast': None},
            {'expr': 'no_of_qualified_nurses_available_exclusively_in_icu_taking_all_the_shifts_together', 'tgt': 'icunursecount', 'cast': None},
            {'expr': 'mou_documents', 'tgt': 'moureference', 'cast': None},
            {'expr': 'mou_status', 'tgt': 'mou_status', 'cast': None},
            {'expr': 'nabh_certified', 'tgt': 'nabhaccreditedindicator', 'cast': None},
            {'expr': 'nursebed_ratio_no_of_qualified_and_registered_nurses_gnm_post_bsc_bsc_msc_nursing_as_proportion_of_occupied_beds', 'tgt': 'nursetobedratio', 'cast': None},
            {'expr': 'span_of_control_nurse_to_patient', 'tgt': 'nurse_to_patient_ratio', 'cast': None},
            {'expr': 'provider_category', 'tgt': 'providercategory', 'cast': None},
            {'expr': 'supplier_id', 'tgt': 'provider_code', 'cast': None},
            {'expr': 'type_of_provider', 'tgt': 'provider_type', 'cast': None},
            {'expr': 'scope_of_supplier', 'tgt': 'servicescopedescription', 'cast': None},
            {'expr': 'medical_speciality', 'tgt': 'specialisation', 'cast': None}
        ],
        'source_tag': 'BUSINESS_PARTNERS_VW_DATA_PARTY_DETAIL_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'stg_mp__pd_prop_sp_pv',
        'alias': 't1',
        'key_expr': 'bagic_employee_code',
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'reason_for_activationdeactivation', 'tgt': 'activationdeactivationreason', 'cast': None},
            {'expr': 'other_details', 'tgt': 'additionaldetailsremarks', 'cast': None},
            {'expr': '(date_of_assessment)::timestamp_ntz', 'tgt': 'assessmentdate', 'cast': None},
            {'expr': 'authorized_by_mfg_co_name', 'tgt': 'authorisingmanufacturername', 'cast': None},
            {'expr': 'reason_for_blacklisting', 'tgt': 'blacklistreason', 'cast': None},
            {'expr': 'contractors_expertise_in_structureproject', 'tgt': 'con_expertise', 'cast': None},
            {'expr': 'designation_of_the_person', 'tgt': 'contact_person_designation', 'cast': None},
            {'expr': 'contact_person_name', 'tgt': 'contact_person_name', 'cast': None},
            {'expr': 'covered_area_in_kms', 'tgt': 'covered_area', 'cast': None},
            {'expr': 'dealer_code', 'tgt': 'dealer_code', 'cast': None},
            {'expr': 'dealer_on_program_type', 'tgt': 'dealerprogrammetype', 'cast': None},
            {'expr': 'dealer_type', 'tgt': 'dealertype', 'cast': None},
            {'expr': 'reason_for_delisting', 'tgt': 'delistingreason', 'cast': None},
            {'expr': 'doctor_bed_ratio_no_of_medical_practitioners_with_mbbs_qualifications_as_proportion_of_beds', 'tgt': 'doctortobedratio', 'cast': None},
            {'expr': 'span_of_control_doctor_to_patient', 'tgt': 'doctortopatientratio', 'cast': None},
            {'expr': 'no_of_companies_empanelled_with', 'tgt': 'empanelledcompaniescount', 'cast': None},
            {'expr': 'no_of_insurance_companies_empanelled_with', 'tgt': 'empanelledinsurercount', 'cast': None},
            {'expr': '(empanelment_request_date)::timestamp_ntz', 'tgt': 'empanelmentrequestdate', 'cast': None},
            {'expr': 'does_the_service_provider_have_pa_insurance_for_employees', 'tgt': 'employeepainsuranceindicator', 'cast': None},
            {'expr': 'name_of_assessor', 'tgt': 'evaluatingassessorname', 'cast': None},
            {'expr': 'no_of_doctors_exclusively_available_for_icu', 'tgt': 'icudoctorcount', 'cast': None},
            {'expr': 'doctorpatientbed_ratio_in_icu_no_of_medical_practitioners_exclusively_for_icu_as_proportion_of_beds_in_icu', 'tgt': 'icudoctortobedratio', 'cast': None},
            {'expr': 'nursepatient_bed_ratio_in_icu_number_of_qualified_nurses_exclusively_for_icu_as_proportion_of_beds_in_icu', 'tgt': 'icunursetobedratio', 'cast': None},
            {'expr': 'visited_by_bagic_person', 'tgt': 'insurervisitconductedindicator', 'cast': None},
            {'expr': 'lkq_parts_accepted', 'tgt': 'lkqpartsacceptedindicator', 'cast': None},
            {'expr': 'manager_confidential_report', 'tgt': 'managerconfidentialreport', 'cast': None},
            {'expr': 'manager_recommendation_on_vendor', 'tgt': 'managerrecommendationonvendor', 'cast': None},
            {'expr': 'mou_details', 'tgt': 'moudetail', 'cast': None},
            {'expr': '(date_of_mou_revision)::timestamp_ntz', 'tgt': 'mourevisiondate', 'cast': None},
            {'expr': 'type_of_mou', 'tgt': 'moutype', 'cast': None},
            {'expr': '(mou_validity_end_date)::timestamp_ntz', 'tgt': 'mouvalidityenddate', 'cast': None},
            {'expr': '(mou_validity_start_date)::timestamp_ntz', 'tgt': 'mouvaliditystartdate', 'cast': None},
            {'expr': 'nabh_accreditation_level', 'tgt': 'nabhaccreditationlevel', 'cast': None},
            {'expr': 'national_tieup_information', 'tgt': 'national_tie_up_information', 'cast': None},
            {'expr': 'nearest_dm_branch', 'tgt': 'nearestservicingbranchreference', 'cast': None},
            {'expr': 'hospital_status_remark', 'tgt': 'networkstatusremark', 'cast': None},
            {'expr': 'nondisclosure_initiated', 'tgt': 'nondisclosureagreementstatus', 'cast': None},
            {'expr': 'normal_offer', 'tgt': 'normaloffer', 'cast': None},
            {'expr': 'does_the_service_provider_have_fire_insurance_policy_for_his_office', 'tgt': 'officefireinsuranceindicator', 'cast': None},
            {'expr': 'office_manager', 'tgt': 'officemanagername', 'cast': None},
            {'expr': 'online_hospital_reference_number', 'tgt': 'onlineproviderreferencenumber', 'cast': None},
            {'expr': 'operating_hrs', 'tgt': 'operatinghoursdescription', 'cast': None},
            {'expr': 'location_restriction', 'tgt': 'operatinglocationrestriction', 'cast': None},
            {'expr': 'operation_from_office_or_residence_or_office_cum_residence_total', 'tgt': 'operationbasetype', 'cast': None},
            {'expr': 'place_of_operation', 'tgt': 'operation_place', 'cast': None},
            {'expr': 'operation_from_office_or_residence_or_office_cum_residence_for_bagic', 'tgt': 'operationplaceforinsurerwork', 'cast': None},
            {'expr': 'origin_of_the_company', 'tgt': 'origin_comp', 'cast': None},
            {'expr': 'origin_of_the_contractor', 'tgt': 'origin_cont', 'cast': None},
            {'expr': 'other_services', 'tgt': 'otherservicesdescription', 'cast': None},
            {'expr': 'provider_doctor_details', 'tgt': 'paneldoctordetails', 'cast': None},
            {'expr': 'partner_details', 'tgt': 'partnerdescription', 'cast': None},
            {'expr': 'ppn_types', 'tgt': 'ppntype', 'cast': None},
            {'expr': 'previous_provider_reference', 'tgt': 'previousproviderreference', 'cast': None},
            {'expr': 'provider_priority', 'tgt': 'priority', 'cast': None},
            {'expr': 'medical_establishment_indemnity_cover_present', 'tgt': 'professionalindemnitycoverindicator', 'cast': None},
            {'expr': 'profile_of_the_service_provider', 'tgt': 'providerprofiledescription', 'cast': None},
            {'expr': '(reactivation_date)::timestamp_ntz', 'tgt': 'reactivationdate', 'cast': None},
            {'expr': 'reason_for_reactivation', 'tgt': 'reactivationreason', 'cast': None},
            {'expr': 'service_status', 'tgt': 'serviceengagementstatus', 'cast': None},
            {'expr': 'is_a_service_locator_provider', 'tgt': 'servicelocatorproviderindicator', 'cast': None},
            {'expr': 'service_remarks', 'tgt': 'serviceremarks', 'cast': None},
            {'expr': 'single_speciality', 'tgt': 'singlespecialityindicator', 'cast': None},
            {'expr': 'specialized_to_repairer_make', 'tgt': 'specialisedrepairermake', 'cast': None},
            {'expr': 'supplier_details', 'tgt': 'supplierdetaildescription', 'cast': None},
            {'expr': 'supplier_location', 'tgt': 'supplierlocationdescription', 'cast': None},
            {'expr': 'supplier_name', 'tgt': 'suppliername', 'cast': None},
            {'expr': 'teaching_or_training', 'tgt': 'teachinginstitutionindicator', 'cast': None},
            {'expr': 'tpa_coordinator_email_id', 'tgt': 'tpacoordinatoremailaddress', 'cast': None},
            {'expr': 'tpa_coordinator_mobile_no', 'tgt': 'tpacoordinatormobilenumber', 'cast': None},
            {'expr': 'tpa_coordinator_name', 'tgt': 'tpacoordinatorname', 'cast': None},
            {'expr': 'tpa_timings_for_sun', 'tgt': 'tpadeskoperatinghourssunday', 'cast': None},
            {'expr': 'tpa_timings_mon_to_sat', 'tgt': 'tpadeskoperatinghoursweekday', 'cast': None},
            {'expr': 'used_car_dealer', 'tgt': 'usedcardealerindicator', 'cast': None},
            {'expr': 'makes_sold', 'tgt': 'vehiclemakeshandled', 'cast': None},
            {'expr': 'vendor_evaluation', 'tgt': 'vendorevaluationoutcome', 'cast': None},
            {'expr': 'vendor_evaluation_template', 'tgt': 'vendorevaluationtemplatereference', 'cast': None},
            {'expr': 'no_of_consultant_who_are_not_on_rolls_of_the_hospital', 'tgt': 'visitingconsultantcount', 'cast': None},
            {'expr': 'no_of_surgeons_or_interventionistsnot_on_full_time_roll_of_hospital', 'tgt': 'visitingsurgeoncount', 'cast': None},
            {'expr': 'workshop_category', 'tgt': 'workshop_category', 'cast': None},
            {'expr': 'workshop_class', 'tgt': 'workshop_class', 'cast': None}
        ],
        'source_tag': 'pd_prop_sp_pv'
    }
] -%}
{%- set output_columns = ['deempanelmentdate', 'delistingdate', 'delistingindicator', 'empanelment_date', 'evaluationdate', 'icunursecount', 'moureference', 'mou_status', 'nabhaccreditedindicator', 'nursetobedratio', 'nurse_to_patient_ratio', 'providercategory', 'provider_code', 'provider_type', 'servicescopedescription', 'specialisation', 'activationdeactivationreason', 'additionaldetailsremarks', 'assessmentdate', 'authorisingmanufacturername', 'blacklistreason', 'con_expertise', 'contact_person_designation', 'contact_person_name', 'covered_area', 'dealer_code', 'dealerprogrammetype', 'dealertype', 'delistingreason', 'doctortobedratio', 'doctortopatientratio', 'empanelledcompaniescount', 'empanelledinsurercount', 'empanelmentrequestdate', 'employeepainsuranceindicator', 'evaluatingassessorname', 'icudoctorcount', 'icudoctortobedratio', 'icunursetobedratio', 'insurervisitconductedindicator', 'lkqpartsacceptedindicator', 'managerconfidentialreport', 'managerrecommendationonvendor', 'moudetail', 'mourevisiondate', 'moutype', 'mouvalidityenddate', 'mouvaliditystartdate', 'nabhaccreditationlevel', 'national_tie_up_information', 'nearestservicingbranchreference', 'networkstatusremark', 'nondisclosureagreementstatus', 'normaloffer', 'officefireinsuranceindicator', 'officemanagername', 'onlineproviderreferencenumber', 'operatinghoursdescription', 'operatinglocationrestriction', 'operationbasetype', 'operation_place', 'operationplaceforinsurerwork', 'origin_comp', 'origin_cont', 'otherservicesdescription', 'paneldoctordetails', 'partnerdescription', 'ppntype', 'previousproviderreference', 'priority', 'professionalindemnitycoverindicator', 'providerprofiledescription', 'reactivationdate', 'reactivationreason', 'serviceengagementstatus', 'servicelocatorproviderindicator', 'serviceremarks', 'singlespecialityindicator', 'specialisedrepairermake', 'supplierdetaildescription', 'supplierlocationdescription', 'suppliername', 'teachinginstitutionindicator', 'tpacoordinatoremailaddress', 'tpacoordinatormobilenumber', 'tpacoordinatorname', 'tpadeskoperatinghourssunday', 'tpadeskoperatinghoursweekday', 'usedcardealerindicator', 'vehiclemakeshandled', 'vendorevaluationoutcome', 'vendorevaluationtemplatereference', 'visitingconsultantcount', 'visitingsurgeoncount', 'workshop_category', 'workshop_class'] -%}
{%- set coalesce_rules = {
    'deempanelmentdate': ['t0'],
    'delistingdate': ['t0'],
    'delistingindicator': ['t0'],
    'empanelment_date': ['t0'],
    'evaluationdate': ['t0'],
    'icunursecount': ['t0'],
    'moureference': ['t0'],
    'mou_status': ['t0'],
    'nabhaccreditedindicator': ['t0'],
    'nursetobedratio': ['t0'],
    'nurse_to_patient_ratio': ['t0'],
    'providercategory': ['t0'],
    'provider_code': ['t0'],
    'provider_type': ['t0'],
    'servicescopedescription': ['t0'],
    'specialisation': ['t0'],
    'activationdeactivationreason': ['t1'],
    'additionaldetailsremarks': ['t1'],
    'assessmentdate': ['t1'],
    'authorisingmanufacturername': ['t1'],
    'blacklistreason': ['t1'],
    'con_expertise': ['t1'],
    'contact_person_designation': ['t1'],
    'contact_person_name': ['t1'],
    'covered_area': ['t1'],
    'dealer_code': ['t1'],
    'dealerprogrammetype': ['t1'],
    'dealertype': ['t1'],
    'delistingreason': ['t1'],
    'doctortobedratio': ['t1'],
    'doctortopatientratio': ['t1'],
    'empanelledcompaniescount': ['t1'],
    'empanelledinsurercount': ['t1'],
    'empanelmentrequestdate': ['t1'],
    'employeepainsuranceindicator': ['t1'],
    'evaluatingassessorname': ['t1'],
    'icudoctorcount': ['t1'],
    'icudoctortobedratio': ['t1'],
    'icunursetobedratio': ['t1'],
    'insurervisitconductedindicator': ['t1'],
    'lkqpartsacceptedindicator': ['t1'],
    'managerconfidentialreport': ['t1'],
    'managerrecommendationonvendor': ['t1'],
    'moudetail': ['t1'],
    'mourevisiondate': ['t1'],
    'moutype': ['t1'],
    'mouvalidityenddate': ['t1'],
    'mouvaliditystartdate': ['t1'],
    'nabhaccreditationlevel': ['t1'],
    'national_tie_up_information': ['t1'],
    'nearestservicingbranchreference': ['t1'],
    'networkstatusremark': ['t1'],
    'nondisclosureagreementstatus': ['t1'],
    'normaloffer': ['t1'],
    'officefireinsuranceindicator': ['t1'],
    'officemanagername': ['t1'],
    'onlineproviderreferencenumber': ['t1'],
    'operatinghoursdescription': ['t1'],
    'operatinglocationrestriction': ['t1'],
    'operationbasetype': ['t1'],
    'operation_place': ['t1'],
    'operationplaceforinsurerwork': ['t1'],
    'origin_comp': ['t1'],
    'origin_cont': ['t1'],
    'otherservicesdescription': ['t1'],
    'paneldoctordetails': ['t1'],
    'partnerdescription': ['t1'],
    'ppntype': ['t1'],
    'previousproviderreference': ['t1'],
    'priority': ['t1'],
    'professionalindemnitycoverindicator': ['t1'],
    'providerprofiledescription': ['t1'],
    'reactivationdate': ['t1'],
    'reactivationreason': ['t1'],
    'serviceengagementstatus': ['t1'],
    'servicelocatorproviderindicator': ['t1'],
    'serviceremarks': ['t1'],
    'singlespecialityindicator': ['t1'],
    'specialisedrepairermake': ['t1'],
    'supplierdetaildescription': ['t1'],
    'supplierlocationdescription': ['t1'],
    'suppliername': ['t1'],
    'teachinginstitutionindicator': ['t1'],
    'tpacoordinatoremailaddress': ['t1'],
    'tpacoordinatormobilenumber': ['t1'],
    'tpacoordinatorname': ['t1'],
    'tpadeskoperatinghourssunday': ['t1'],
    'tpadeskoperatinghoursweekday': ['t1'],
    'usedcardealerindicator': ['t1'],
    'vehiclemakeshandled': ['t1'],
    'vendorevaluationoutcome': ['t1'],
    'vendorevaluationtemplatereference': ['t1'],
    'visitingconsultantcount': ['t1'],
    'visitingsurgeoncount': ['t1'],
    'workshop_category': ['t1'],
    'workshop_class': ['t1']
} %}
with
{%- for src in sources %}
{{ src.alias }}_raw as (
    select
        {{ src.key_expr }} as parent_bk,
        {%- for col in src.columns %}
        {%- if col.cast %}
        nullif(trim(to_varchar({{ col.expr }})), '')::{{ col.cast }} as {{ col.tgt }},
        {%- else %}
        nullif(trim(to_varchar({{ col.expr }})), '') as {{ col.tgt }},
        {%- endif %}
        {%- endfor %}
        {{ src.ldts_column }} as ldts
    from {{ ref(src.model) }}
),
{{ src.alias }} as (
    select * from {{ src.alias }}_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc{% if src.columns %}, hash({% for col in src.columns %}{{ col.tgt }}{% if not loop.last %}, {% endif %}{% endfor %}) desc{% endif %}) = 1
),
{%- endfor %}
all_keys as (
    {%- for src in sources %}
    select parent_bk from {{ src.alias }}
    {%- if not loop.last %}
    union
    {%- endif %}
    {%- endfor %}
)
select
    ak.parent_bk,
    {%- for col in output_columns %}
    {%- if coalesce_rules[col] | length == 1 %}
    {{ coalesce_rules[col][0] }}.{{ col }} as {{ col }},
    {%- else %}
    coalesce({% for a in coalesce_rules[col] %}{{ a }}.{{ col }}{% if not loop.last %}, {% endif %}{% endfor %}) as {{ col }},
    {%- endif %}
    {%- endfor %}
    array_to_string(array_construct_compact(
        {%- for src in sources %}
        case when {{ src.alias }}.parent_bk is not null then '{{ src.source_tag }}' end{% if not loop.last %},{% endif %}
        {%- endfor %}
    ), ', ') as record_source,
    greatest_ignore_nulls({% for src in sources %}{{ src.alias }}.ldts{% if not loop.last %}, {% endif %}{% endfor %}) as load_datetime
from all_keys ak
{%- for src in sources %}
left join {{ src.alias }} on {{ src.alias }}.parent_bk = ak.parent_bk
{%- endfor %}
