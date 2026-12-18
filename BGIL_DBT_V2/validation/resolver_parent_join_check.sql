-- Resolver parent-join check (Maximus Travel), generated Dec 2026 for the resolver review.
-- Run BEFORE `dbt run` of the resolvers: the RESOLVED_MT__* views in INTERMEDIATE still hold the OLD code, the
-- subquery n runs the NEW code straight on the stg1 views.
-- One row per resolver:
--   stg1_rows      rows of the resolver's own stg1 view (b)
--   old_rows       rows of the deployed (old) resolver view; > stg1_rows = the old joins copied rows
--   new_rows       rows with the new joins; expect = stg1_rows (PARENT_RECORD_HASH -> RECORD_HASH is one row)
--   old_not_null / new_not_null   non-null count per walk column; new should be close to stg1_rows
-- Then the two root checks at the end (policy and quote documents).
use schema BAGIC_PREPROD_CURATED_DB.INTERMEDIATE;

select 'resolved_mt__uwr_pol_ins_cov' as resolver,
       (select count(*) from STG_MT__UWR_POL_INS_COV) as stg1_rows,
       o.old_rows, n.new_rows, o.old_not_null, n.new_not_null
from (select count(*) as old_rows, object_construct('w0_policy_number', count(w0_policy_number), 'w1_pol_risk_id', count(w1_pol_risk_id)) as old_not_null from RESOLVED_MT__UWR_POL_INS_COV) o,
     (select count(*) as new_rows, object_construct('w0_policy_number', count(w0_policy_number), 'w1_pol_risk_id', count(w1_pol_risk_id)) as new_not_null from (
          select
              b.*,
              w0_policy_number_d.policy_number as w0_policy_number,
              w1_pol_risk_id_p0.pol_risk_id as w1_pol_risk_id
          from STG_MT__UWR_POL_INS_COV b
          left join STG_MT__UWR_POL w0_policy_number_d
              on w0_policy_number_d.foreign_key = b.foreign_key
          left join STG_MT__UWR_POL_INS w1_pol_risk_id_p0
              on w1_pol_risk_id_p0.record_hash = b.parent_record_hash
     )) n
union all
select 'resolved_mt__uwr_pol_ins_cov_covp_sp_pv' as resolver,
       (select count(*) from STG_MT__UWR_POL_INS_COV_COVP_SP_PV) as stg1_rows,
       o.old_rows, n.new_rows, o.old_not_null, n.new_not_null
from (select count(*) as old_rows, object_construct('w0_policy_number', count(w0_policy_number), 'w1_pol_risk_id', count(w1_pol_risk_id), 'w2_cover_code', count(w2_cover_code)) as old_not_null from RESOLVED_MT__UWR_POL_INS_COV_COVP_SP_PV) o,
     (select count(*) as new_rows, object_construct('w0_policy_number', count(w0_policy_number), 'w1_pol_risk_id', count(w1_pol_risk_id), 'w2_cover_code', count(w2_cover_code)) as new_not_null from (
          select
              b.*,
              w0_policy_number_d.policy_number as w0_policy_number,
              ins.pol_risk_id as w1_pol_risk_id,
              cov.cover_code as w2_cover_code
          from STG_MT__UWR_POL_INS_COV_COVP_SP_PV b
          left join STG_MT__UWR_POL w0_policy_number_d
              on w0_policy_number_d.foreign_key = b.foreign_key
          left join STG_MT__UWR_POL_INS_COV_COVP covp
              on covp.record_hash = b.parent_record_hash
          left join STG_MT__UWR_POL_INS_COV cov
              on cov.record_hash = covp.parent_record_hash
          left join STG_MT__UWR_POL_INS ins
              on ins.record_hash = cov.parent_record_hash
     )) n
union all
select 'resolved_mt__uwr_pol_ins_mbr' as resolver,
       (select count(*) from STG_MT__UWR_POL_INS_MBR) as stg1_rows,
       o.old_rows, n.new_rows, o.old_not_null, n.new_not_null
from (select count(*) as old_rows, object_construct('w0_policy_number', count(w0_policy_number)) as old_not_null from RESOLVED_MT__UWR_POL_INS_MBR) o,
     (select count(*) as new_rows, object_construct('w0_policy_number', count(w0_policy_number)) as new_not_null from (
          select
              b.*,
              w0_policy_number_p1.policy_number as w0_policy_number
          from STG_MT__UWR_POL_INS_MBR b
          left join STG_MT__UWR_POL_INS w0_policy_number_p0
              on w0_policy_number_p0.record_hash = b.parent_record_hash
          left join STG_MT__UWR_POL w0_policy_number_p1
              on w0_policy_number_p1.record_hash = w0_policy_number_p0.parent_record_hash
     )) n
union all
select 'resolved_mt__uwr_pol_ins_mbr_pa' as resolver,
       (select count(*) from STG_MT__UWR_POL_INS_MBR_PA) as stg1_rows,
       o.old_rows, n.new_rows, o.old_not_null, n.new_not_null
from (select count(*) as old_rows, object_construct('w0_party_code', count(w0_party_code)) as old_not_null from RESOLVED_MT__UWR_POL_INS_MBR_PA) o,
     (select count(*) as new_rows, object_construct('w0_party_code', count(w0_party_code)) as new_not_null from (
          select
              b.*,
              w0_party_code_p0.party_code as w0_party_code
          from STG_MT__UWR_POL_INS_MBR_PA b
          left join STG_MT__UWR_POL_INS_MBR w0_party_code_p0
              on w0_party_code_p0.record_hash = b.parent_record_hash
     )) n
union all
select 'resolved_mt__uwr_pol_ins_mbr_pa_address_prop_pv' as resolver,
       (select count(*) from STG_MT__UWR_POL_INS_MBR_PA_ADDRESS_PROP_PV) as stg1_rows,
       o.old_rows, n.new_rows, o.old_not_null, n.new_not_null
from (select count(*) as old_rows, object_construct('w0_party_code', count(w0_party_code)) as old_not_null from RESOLVED_MT__UWR_POL_INS_MBR_PA_ADDRESS_PROP_PV) o,
     (select count(*) as new_rows, object_construct('w0_party_code', count(w0_party_code)) as new_not_null from (
          select
              b.*,
              w0_party_code_p2.party_code as w0_party_code
          from STG_MT__UWR_POL_INS_MBR_PA_ADDRESS_PROP_PV b
          left join STG_MT__UWR_POL_INS_MBR_PA w0_party_code_p1
              on w0_party_code_p1.record_hash = b.parent_record_hash
          left join STG_MT__UWR_POL_INS_MBR w0_party_code_p2
              on w0_party_code_p2.record_hash = w0_party_code_p1.parent_record_hash
     )) n
union all
select 'resolved_mt__uwr_pol_ins_mbr_party_relation' as resolver,
       (select count(*) from STG_MT__UWR_POL_INS_MBR_PARTY_RELATION) as stg1_rows,
       o.old_rows, n.new_rows, o.old_not_null, n.new_not_null
from (select count(*) as old_rows, object_construct('w0_party_code', count(w0_party_code)) as old_not_null from RESOLVED_MT__UWR_POL_INS_MBR_PARTY_RELATION) o,
     (select count(*) as new_rows, object_construct('w0_party_code', count(w0_party_code)) as new_not_null from (
          select
              b.*,
              w0_party_code_p0.party_code as w0_party_code
          from STG_MT__UWR_POL_INS_MBR_PARTY_RELATION b
          left join STG_MT__UWR_POL_INS_MBR w0_party_code_p0
              on w0_party_code_p0.record_hash = b.parent_record_hash
     )) n
union all
select 'resolved_mt__uwr_pol_ins_mbr_pp_msp_msd_prop_pv' as resolver,
       (select count(*) from STG_MT__UWR_POL_INS_MBR_PP_MSP_MSD_PROP_PV) as stg1_rows,
       o.old_rows, n.new_rows, o.old_not_null, n.new_not_null
from (select count(*) as old_rows, object_construct('w0_party_code', count(w0_party_code)) as old_not_null from RESOLVED_MT__UWR_POL_INS_MBR_PP_MSP_MSD_PROP_PV) o,
     (select count(*) as new_rows, object_construct('w0_party_code', count(w0_party_code)) as new_not_null from (
          select
              b.*,
              w0_party_code_p4.party_code as w0_party_code
          from STG_MT__UWR_POL_INS_MBR_PP_MSP_MSD_PROP_PV b
          left join STG_MT__UWR_POL_INS_MBR_PP_MSP_MSD w0_party_code_p1
              on w0_party_code_p1.record_hash = b.parent_record_hash
          left join STG_MT__UWR_POL_INS_MBR_PP_MSP w0_party_code_p2
              on w0_party_code_p2.record_hash = w0_party_code_p1.parent_record_hash
          left join STG_MT__UWR_POL_INS_MBR_PP w0_party_code_p3
              on w0_party_code_p3.record_hash = w0_party_code_p2.parent_record_hash
          left join STG_MT__UWR_POL_INS_MBR w0_party_code_p4
              on w0_party_code_p4.record_hash = w0_party_code_p3.parent_record_hash
     )) n
union all
select 'resolved_mt__uwr_pol_ins_mbr_pp_sp_pv' as resolver,
       (select count(*) from STG_MT__UWR_POL_INS_MBR_PP_SP_PV) as stg1_rows,
       o.old_rows, n.new_rows, o.old_not_null, n.new_not_null
from (select count(*) as old_rows, object_construct('w0_party_code', count(w0_party_code)) as old_not_null from RESOLVED_MT__UWR_POL_INS_MBR_PP_SP_PV) o,
     (select count(*) as new_rows, object_construct('w0_party_code', count(w0_party_code)) as new_not_null from (
          select
              b.*,
              w0_party_code_p2.party_code as w0_party_code
          from STG_MT__UWR_POL_INS_MBR_PP_SP_PV b
          left join STG_MT__UWR_POL_INS_MBR_PP w0_party_code_p1
              on w0_party_code_p1.record_hash = b.parent_record_hash
          left join STG_MT__UWR_POL_INS_MBR w0_party_code_p2
              on w0_party_code_p2.record_hash = w0_party_code_p1.parent_record_hash
     )) n
union all
select 'resolved_mt__uwr_pol_ins_rskp_msp_msd_prop_pv' as resolver,
       (select count(*) from STG_MT__UWR_POL_INS_RSKP_MSP_MSD_PROP_PV) as stg1_rows,
       o.old_rows, n.new_rows, o.old_not_null, n.new_not_null
from (select count(*) as old_rows, object_construct('w0_policy_number', count(w0_policy_number), 'w1_pol_risk_id', count(w1_pol_risk_id)) as old_not_null from RESOLVED_MT__UWR_POL_INS_RSKP_MSP_MSD_PROP_PV) o,
     (select count(*) as new_rows, object_construct('w0_policy_number', count(w0_policy_number), 'w1_pol_risk_id', count(w1_pol_risk_id)) as new_not_null from (
          select
              b.*,
              w0_policy_number_d.policy_number as w0_policy_number,
              w1_pol_risk_id_p4.pol_risk_id as w1_pol_risk_id
          from STG_MT__UWR_POL_INS_RSKP_MSP_MSD_PROP_PV b
          left join STG_MT__UWR_POL w0_policy_number_d
              on w0_policy_number_d.foreign_key = b.foreign_key
          left join STG_MT__UWR_POL_INS_RSKP_MSP_MSD w1_pol_risk_id_p1
              on w1_pol_risk_id_p1.record_hash = b.parent_record_hash
          left join STG_MT__UWR_POL_INS_RSKP_MSP w1_pol_risk_id_p2
              on w1_pol_risk_id_p2.record_hash = w1_pol_risk_id_p1.parent_record_hash
          left join STG_MT__UWR_POL_INS_RSKP w1_pol_risk_id_p3
              on w1_pol_risk_id_p3.record_hash = w1_pol_risk_id_p2.parent_record_hash
          left join STG_MT__UWR_POL_INS w1_pol_risk_id_p4
              on w1_pol_risk_id_p4.record_hash = w1_pol_risk_id_p3.parent_record_hash
     )) n
union all
select 'resolved_mt__uwr_pol_ins_rskp_sp_pv' as resolver,
       (select count(*) from STG_MT__UWR_POL_INS_RSKP_SP_PV) as stg1_rows,
       o.old_rows, n.new_rows, o.old_not_null, n.new_not_null
from (select count(*) as old_rows, object_construct('w0_policy_number', count(w0_policy_number), 'w1_pol_risk_id', count(w1_pol_risk_id), 'w2_policy_holder_code', count(w2_policy_holder_code), 'w3_product_code', count(w3_product_code)) as old_not_null from RESOLVED_MT__UWR_POL_INS_RSKP_SP_PV) o,
     (select count(*) as new_rows, object_construct('w0_policy_number', count(w0_policy_number), 'w1_pol_risk_id', count(w1_pol_risk_id), 'w2_policy_holder_code', count(w2_policy_holder_code), 'w3_product_code', count(w3_product_code)) as new_not_null from (
          select
              b.*,
              uwr_pol.policy_number as w0_policy_number,
              uwr_pol_ins.pol_risk_id as w1_pol_risk_id,
              uwr_pol.policy_holder_code as w2_policy_holder_code,
              uwr_pol.product_code as w3_product_code
          from STG_MT__UWR_POL_INS_RSKP_SP_PV b
          left join STG_MT__UWR_POL uwr_pol
              on uwr_pol.foreign_key = b.foreign_key
          left join STG_MT__UWR_POL_INS_RSKP uwr_pol_ins_rskp
              on uwr_pol_ins_rskp.record_hash = b.parent_record_hash
          left join STG_MT__UWR_POL_INS uwr_pol_ins
              on uwr_pol_ins.record_hash = uwr_pol_ins_rskp.parent_record_hash
     )) n
union all
select 'resolved_mt__uwr_pol_off_oa' as resolver,
       (select count(*) from STG_MT__UWR_POL_OFF_OA) as stg1_rows,
       o.old_rows, n.new_rows, o.old_not_null, n.new_not_null
from (select count(*) as old_rows, object_construct('w0_office_code', count(w0_office_code)) as old_not_null from RESOLVED_MT__UWR_POL_OFF_OA) o,
     (select count(*) as new_rows, object_construct('w0_office_code', count(w0_office_code)) as new_not_null from (
          select
              b.*,
              w0_office_code_p0.office_code as w0_office_code
          from STG_MT__UWR_POL_OFF_OA b
          left join STG_MT__UWR_POL_OFF w0_office_code_p0
              on w0_office_code_p0.record_hash = b.parent_record_hash
     )) n
union all
select 'resolved_mt__uwr_pol_off_oa_address_prop_pv' as resolver,
       (select count(*) from STG_MT__UWR_POL_OFF_OA_ADDRESS_PROP_PV) as stg1_rows,
       o.old_rows, n.new_rows, o.old_not_null, n.new_not_null
from (select count(*) as old_rows, object_construct('w0_address1', count(w0_address1), 'w1_address2', count(w1_address2), 'w2_address3', count(w2_address3), 'w3_city', count(w3_city), 'w4_state', count(w4_state), 'w5_pincode', count(w5_pincode), 'w6_office_code', count(w6_office_code)) as old_not_null from RESOLVED_MT__UWR_POL_OFF_OA_ADDRESS_PROP_PV) o,
     (select count(*) as new_rows, object_construct('w0_address1', count(w0_address1), 'w1_address2', count(w1_address2), 'w2_address3', count(w2_address3), 'w3_city', count(w3_city), 'w4_state', count(w4_state), 'w5_pincode', count(w5_pincode), 'w6_office_code', count(w6_office_code)) as new_not_null from (
          select
              b.*,
              uwr_pol_off_oa.address1 as w0_address1,
              uwr_pol_off_oa.address2 as w1_address2,
              uwr_pol_off_oa.address3 as w2_address3,
              uwr_pol_off_oa.city as w3_city,
              uwr_pol_off_oa.state as w4_state,
              uwr_pol_off_oa.pincode as w5_pincode,
              uwr_pol_off.office_code as w6_office_code
          from STG_MT__UWR_POL_OFF_OA_ADDRESS_PROP_PV b
          left join STG_MT__UWR_POL_OFF_OA uwr_pol_off_oa
              on uwr_pol_off_oa.record_hash = b.parent_record_hash
          left join STG_MT__UWR_POL_OFF uwr_pol_off
              on uwr_pol_off.record_hash = uwr_pol_off_oa.parent_record_hash
     )) n
union all
select 'resolved_mt__uwr_pol_polp_sp_pv' as resolver,
       (select count(*) from STG_MT__UWR_POL_POLP_SP_PV) as stg1_rows,
       o.old_rows, n.new_rows, o.old_not_null, n.new_not_null
from (select count(*) as old_rows, object_construct('w0_policy_number', count(w0_policy_number), 'w1_policy_number', count(w1_policy_number), 'w2_product_code', count(w2_product_code), 'w3_policy_holder_code', count(w3_policy_holder_code)) as old_not_null from RESOLVED_MT__UWR_POL_POLP_SP_PV) o,
     (select count(*) as new_rows, object_construct('w0_policy_number', count(w0_policy_number), 'w1_policy_number', count(w1_policy_number), 'w2_product_code', count(w2_product_code), 'w3_policy_holder_code', count(w3_policy_holder_code)) as new_not_null from (
          select
              b.*,
              uwr_pol.policy_number as w0_policy_number,
              uwr_pol.policy_number as w1_policy_number,
              uwr_pol.product_code as w2_product_code,
              uwr_pol.policy_holder_code as w3_policy_holder_code
          from STG_MT__UWR_POL_POLP_SP_PV b
          left join STG_MT__UWR_POL uwr_pol
              on uwr_pol.foreign_key = b.foreign_key
     )) n
union all
select 'resolved_mt__uwr_pol_prp' as resolver,
       (select count(*) from STG_MT__UWR_POL_PRP) as stg1_rows,
       o.old_rows, n.new_rows, o.old_not_null, n.new_not_null
from (select count(*) as old_rows, object_construct('w0_policy_number', count(w0_policy_number)) as old_not_null from RESOLVED_MT__UWR_POL_PRP) o,
     (select count(*) as new_rows, object_construct('w0_policy_number', count(w0_policy_number)) as new_not_null from (
          select
              b.*,
              w0_policy_number_p0.policy_number as w0_policy_number
          from STG_MT__UWR_POL_PRP b
          left join STG_MT__UWR_POL w0_policy_number_p0
              on w0_policy_number_p0.record_hash = b.parent_record_hash
     )) n
union all
select 'resolved_mt__uwr_pol_prp_pa' as resolver,
       (select count(*) from STG_MT__UWR_POL_PRP_PA) as stg1_rows,
       o.old_rows, n.new_rows, o.old_not_null, n.new_not_null
from (select count(*) as old_rows, object_construct('w0_party_code', count(w0_party_code)) as old_not_null from RESOLVED_MT__UWR_POL_PRP_PA) o,
     (select count(*) as new_rows, object_construct('w0_party_code', count(w0_party_code)) as new_not_null from (
          select
              b.*,
              w0_party_code_p0.party_code as w0_party_code
          from STG_MT__UWR_POL_PRP_PA b
          left join STG_MT__UWR_POL_PRP w0_party_code_p0
              on w0_party_code_p0.record_hash = b.parent_record_hash
     )) n
union all
select 'resolved_mt__uwr_pol_prp_pa_address_prop_pv' as resolver,
       (select count(*) from STG_MT__UWR_POL_PRP_PA_ADDRESS_PROP_PV) as stg1_rows,
       o.old_rows, n.new_rows, o.old_not_null, n.new_not_null
from (select count(*) as old_rows, object_construct('w0_party_code', count(w0_party_code)) as old_not_null from RESOLVED_MT__UWR_POL_PRP_PA_ADDRESS_PROP_PV) o,
     (select count(*) as new_rows, object_construct('w0_party_code', count(w0_party_code)) as new_not_null from (
          select
              b.*,
              w0_party_code_p2.party_code as w0_party_code
          from STG_MT__UWR_POL_PRP_PA_ADDRESS_PROP_PV b
          left join STG_MT__UWR_POL_PRP_PA w0_party_code_p1
              on w0_party_code_p1.record_hash = b.parent_record_hash
          left join STG_MT__UWR_POL_PRP w0_party_code_p2
              on w0_party_code_p2.record_hash = w0_party_code_p1.parent_record_hash
     )) n
union all
select 'resolved_mt__uwr_pol_prp_party_relation' as resolver,
       (select count(*) from STG_MT__UWR_POL_PRP_PARTY_RELATION) as stg1_rows,
       o.old_rows, n.new_rows, o.old_not_null, n.new_not_null
from (select count(*) as old_rows, object_construct('w0_party_code', count(w0_party_code)) as old_not_null from RESOLVED_MT__UWR_POL_PRP_PARTY_RELATION) o,
     (select count(*) as new_rows, object_construct('w0_party_code', count(w0_party_code)) as new_not_null from (
          select
              b.*,
              w0_party_code_p0.party_code as w0_party_code
          from STG_MT__UWR_POL_PRP_PARTY_RELATION b
          left join STG_MT__UWR_POL_PRP w0_party_code_p0
              on w0_party_code_p0.record_hash = b.parent_record_hash
     )) n
union all
select 'resolved_mt__uwr_pol_prp_pp_msp_msd_prop_pv' as resolver,
       (select count(*) from STG_MT__UWR_POL_PRP_PP_MSP_MSD_PROP_PV) as stg1_rows,
       o.old_rows, n.new_rows, o.old_not_null, n.new_not_null
from (select count(*) as old_rows, object_construct('w0_party_code', count(w0_party_code)) as old_not_null from RESOLVED_MT__UWR_POL_PRP_PP_MSP_MSD_PROP_PV) o,
     (select count(*) as new_rows, object_construct('w0_party_code', count(w0_party_code)) as new_not_null from (
          select
              b.*,
              w0_party_code_p4.party_code as w0_party_code
          from STG_MT__UWR_POL_PRP_PP_MSP_MSD_PROP_PV b
          left join STG_MT__UWR_POL_PRP_PP_MSP_MSD w0_party_code_p1
              on w0_party_code_p1.record_hash = b.parent_record_hash
          left join STG_MT__UWR_POL_PRP_PP_MSP w0_party_code_p2
              on w0_party_code_p2.record_hash = w0_party_code_p1.parent_record_hash
          left join STG_MT__UWR_POL_PRP_PP w0_party_code_p3
              on w0_party_code_p3.record_hash = w0_party_code_p2.parent_record_hash
          left join STG_MT__UWR_POL_PRP w0_party_code_p4
              on w0_party_code_p4.record_hash = w0_party_code_p3.parent_record_hash
     )) n
union all
select 'resolved_mt__uwr_qpd_polp' as resolver,
       (select count(*) from STG_MT__UWR_QPD_POLP) as stg1_rows,
       o.old_rows, n.new_rows, o.old_not_null, n.new_not_null
from (select count(*) as old_rows, object_construct('w0_policy_quote_number', count(w0_policy_quote_number)) as old_not_null from RESOLVED_MT__UWR_QPD_POLP) o,
     (select count(*) as new_rows, object_construct('w0_policy_quote_number', count(w0_policy_quote_number)) as new_not_null from (
          select
              b.*,
              w0_policy_quote_number_p0.policy_quote_number as w0_policy_quote_number
          from STG_MT__UWR_QPD_POLP b
          left join STG_MT__UWR_QPD w0_policy_quote_number_p0
              on w0_policy_quote_number_p0.record_hash = b.parent_record_hash
     )) n
union all
select 'resolved_mt__uwr_qpd_polp_rl_pv' as resolver,
       (select count(*) from STG_MT__UWR_QPD_POLP_RL_PV) as stg1_rows,
       o.old_rows, n.new_rows, o.old_not_null, n.new_not_null
from (select count(*) as old_rows, object_construct('w0_policy_quote_number', count(w0_policy_quote_number), 'w1_product_code', count(w1_product_code), 'w2_policy_holder_code', count(w2_policy_holder_code)) as old_not_null from RESOLVED_MT__UWR_QPD_POLP_RL_PV) o,
     (select count(*) as new_rows, object_construct('w0_policy_quote_number', count(w0_policy_quote_number), 'w1_product_code', count(w1_product_code), 'w2_policy_holder_code', count(w2_policy_holder_code)) as new_not_null from (
          select
              b.*,
              uwr_qpd.policy_quote_number as w0_policy_quote_number,
              uwr_qpd.product_code as w1_product_code,
              uwr_qpd.policy_holder_code as w2_policy_holder_code
          from STG_MT__UWR_QPD_POLP_RL_PV b
          left join STG_MT__UWR_QPD_POLP uwr_qpd_polp
              on uwr_qpd_polp.record_hash = b.parent_record_hash
          left join STG_MT__UWR_QPD uwr_qpd
              on uwr_qpd.record_hash = uwr_qpd_polp.parent_record_hash
     )) n
union all
select 'resolved_mt__uwr_qpd_rskl' as resolver,
       (select count(*) from STG_MT__UWR_QPD_RSKL) as stg1_rows,
       o.old_rows, n.new_rows, o.old_not_null, n.new_not_null
from (select count(*) as old_rows, object_construct('w0_policy_quote_number', count(w0_policy_quote_number)) as old_not_null from RESOLVED_MT__UWR_QPD_RSKL) o,
     (select count(*) as new_rows, object_construct('w0_policy_quote_number', count(w0_policy_quote_number)) as new_not_null from (
          select
              b.*,
              w0_policy_quote_number_p0.policy_quote_number as w0_policy_quote_number
          from STG_MT__UWR_QPD_RSKL b
          left join STG_MT__UWR_QPD w0_policy_quote_number_p0
              on w0_policy_quote_number_p0.record_hash = b.parent_record_hash
     )) n
union all
select 'resolved_mt__uwr_qpd_rskl_msp_imsd_inp_pv' as resolver,
       (select count(*) from STG_MT__UWR_QPD_RSKL_MSP_IMSD_INP_PV) as stg1_rows,
       o.old_rows, n.new_rows, o.old_not_null, n.new_not_null
from (select count(*) as old_rows, object_construct('w0_policy_quote_number', count(w0_policy_quote_number), 'w1_pol_risk_id', count(w1_pol_risk_id)) as old_not_null from RESOLVED_MT__UWR_QPD_RSKL_MSP_IMSD_INP_PV) o,
     (select count(*) as new_rows, object_construct('w0_policy_quote_number', count(w0_policy_quote_number), 'w1_pol_risk_id', count(w1_pol_risk_id)) as new_not_null from (
          select
              b.*,
              uwr_qpd.policy_quote_number as w0_policy_quote_number,
              uwr_qpd_rskl.pol_risk_id as w1_pol_risk_id
          from STG_MT__UWR_QPD_RSKL_MSP_IMSD_INP_PV b
          left join STG_MT__UWR_QPD_RSKL_MSP_IMSD_INPUT uwr_qpd_rskl_msp_imsd_input
              on uwr_qpd_rskl_msp_imsd_input.record_hash = b.parent_record_hash
          left join STG_MT__UWR_QPD_RSKL_MSP_INPUT uwr_qpd_rskl_msp_input
              on uwr_qpd_rskl_msp_input.record_hash = uwr_qpd_rskl_msp_imsd_input.parent_record_hash
          left join STG_MT__UWR_QPD_RSKL uwr_qpd_rskl
              on uwr_qpd_rskl.record_hash = uwr_qpd_rskl_msp_input.parent_record_hash
          left join STG_MT__UWR_QPD uwr_qpd
              on uwr_qpd.record_hash = uwr_qpd_rskl.parent_record_hash
     )) n
union all
select 'resolved_mt__uwr_qpd_rskl_rskc' as resolver,
       (select count(*) from STG_MT__UWR_QPD_RSKL_RSKC) as stg1_rows,
       o.old_rows, n.new_rows, o.old_not_null, n.new_not_null
from (select count(*) as old_rows, object_construct('w0_policy_quote_number', count(w0_policy_quote_number), 'w1_pol_risk_id', count(w1_pol_risk_id)) as old_not_null from RESOLVED_MT__UWR_QPD_RSKL_RSKC) o,
     (select count(*) as new_rows, object_construct('w0_policy_quote_number', count(w0_policy_quote_number), 'w1_pol_risk_id', count(w1_pol_risk_id)) as new_not_null from (
          select
              b.*,
              uwr_qpd.policy_quote_number as w0_policy_quote_number,
              uwr_qpd_rskl.pol_risk_id as w1_pol_risk_id
          from STG_MT__UWR_QPD_RSKL_RSKC b
          left join STG_MT__UWR_QPD_RSKL uwr_qpd_rskl
              on uwr_qpd_rskl.record_hash = b.parent_record_hash
          left join STG_MT__UWR_QPD uwr_qpd
              on uwr_qpd.record_hash = uwr_qpd_rskl.parent_record_hash
     )) n
union all
select 'resolved_mt__uwr_qpd_rskl_rskc_rskc_prop' as resolver,
       (select count(*) from STG_MT__UWR_QPD_RSKL_RSKC_RSKC_PROP) as stg1_rows,
       o.old_rows, n.new_rows, o.old_not_null, n.new_not_null
from (select count(*) as old_rows, object_construct('w0_policy_quote_number', count(w0_policy_quote_number)) as old_not_null from RESOLVED_MT__UWR_QPD_RSKL_RSKC_RSKC_PROP) o,
     (select count(*) as new_rows, object_construct('w0_policy_quote_number', count(w0_policy_quote_number)) as new_not_null from (
          select
              b.*,
              w0_policy_quote_number_p2.policy_quote_number as w0_policy_quote_number
          from STG_MT__UWR_QPD_RSKL_RSKC_RSKC_PROP b
          left join STG_MT__UWR_QPD_RSKL_RSKC w0_policy_quote_number_p0
              on w0_policy_quote_number_p0.record_hash = b.parent_record_hash
          left join STG_MT__UWR_QPD_RSKL w0_policy_quote_number_p1
              on w0_policy_quote_number_p1.record_hash = w0_policy_quote_number_p0.parent_record_hash
          left join STG_MT__UWR_QPD w0_policy_quote_number_p2
              on w0_policy_quote_number_p2.record_hash = w0_policy_quote_number_p1.parent_record_hash
     )) n
union all
select 'resolved_mt__uwr_qpd_rskl_rskc_rskc_prop_rl_pv' as resolver,
       (select count(*) from STG_MT__UWR_QPD_RSKL_RSKC_RSKC_PROP_RL_PV) as stg1_rows,
       o.old_rows, n.new_rows, o.old_not_null, n.new_not_null
from (select count(*) as old_rows, object_construct('w0_policy_quote_number', count(w0_policy_quote_number), 'w1_pol_risk_id', count(w1_pol_risk_id), 'w2_cover_code', count(w2_cover_code)) as old_not_null from RESOLVED_MT__UWR_QPD_RSKL_RSKC_RSKC_PROP_RL_PV) o,
     (select count(*) as new_rows, object_construct('w0_policy_quote_number', count(w0_policy_quote_number), 'w1_pol_risk_id', count(w1_pol_risk_id), 'w2_cover_code', count(w2_cover_code)) as new_not_null from (
          select
              b.*,
              uwr_qpd.policy_quote_number as w0_policy_quote_number,
              uwr_qpd_rskl.pol_risk_id as w1_pol_risk_id,
              uwr_qpd_rskl_rskc.cover_code as w2_cover_code
          from STG_MT__UWR_QPD_RSKL_RSKC_RSKC_PROP_RL_PV b
          left join STG_MT__UWR_QPD_RSKL_RSKC_RSKC_PROP uwr_qpd_rskl_rskc_rskc_prop
              on uwr_qpd_rskl_rskc_rskc_prop.record_hash = b.parent_record_hash
          left join STG_MT__UWR_QPD_RSKL_RSKC uwr_qpd_rskl_rskc
              on uwr_qpd_rskl_rskc.record_hash = uwr_qpd_rskl_rskc_rskc_prop.parent_record_hash
          left join STG_MT__UWR_QPD_RSKL uwr_qpd_rskl
              on uwr_qpd_rskl.record_hash = uwr_qpd_rskl_rskc.parent_record_hash
          left join STG_MT__UWR_QPD uwr_qpd
              on uwr_qpd.record_hash = uwr_qpd_rskl.parent_record_hash
     )) n
union all
select 'resolved_mt__uwr_qpd_rskl_rskp' as resolver,
       (select count(*) from STG_MT__UWR_QPD_RSKL_RSKP) as stg1_rows,
       o.old_rows, n.new_rows, o.old_not_null, n.new_not_null
from (select count(*) as old_rows, object_construct('w0_policy_quote_number', count(w0_policy_quote_number)) as old_not_null from RESOLVED_MT__UWR_QPD_RSKL_RSKP) o,
     (select count(*) as new_rows, object_construct('w0_policy_quote_number', count(w0_policy_quote_number)) as new_not_null from (
          select
              b.*,
              w0_policy_quote_number_p1.policy_quote_number as w0_policy_quote_number
          from STG_MT__UWR_QPD_RSKL_RSKP b
          left join STG_MT__UWR_QPD_RSKL w0_policy_quote_number_p0
              on w0_policy_quote_number_p0.record_hash = b.parent_record_hash
          left join STG_MT__UWR_QPD w0_policy_quote_number_p1
              on w0_policy_quote_number_p1.record_hash = w0_policy_quote_number_p0.parent_record_hash
     )) n
union all
select 'resolved_mt__uwr_qpd_rskl_rskp_rl_pv' as resolver,
       (select count(*) from STG_MT__UWR_QPD_RSKL_RSKP_RL_PV) as stg1_rows,
       o.old_rows, n.new_rows, o.old_not_null, n.new_not_null
from (select count(*) as old_rows, object_construct('w0_policy_quote_number', count(w0_policy_quote_number), 'w1_pol_risk_id', count(w1_pol_risk_id), 'w2_policy_holder_code', count(w2_policy_holder_code), 'w3_product_code', count(w3_product_code)) as old_not_null from RESOLVED_MT__UWR_QPD_RSKL_RSKP_RL_PV) o,
     (select count(*) as new_rows, object_construct('w0_policy_quote_number', count(w0_policy_quote_number), 'w1_pol_risk_id', count(w1_pol_risk_id), 'w2_policy_holder_code', count(w2_policy_holder_code), 'w3_product_code', count(w3_product_code)) as new_not_null from (
          select
              b.*,
              uwr_qpd.policy_quote_number as w0_policy_quote_number,
              uwr_qpd_rskl.pol_risk_id as w1_pol_risk_id,
              uwr_qpd.policy_holder_code as w2_policy_holder_code,
              uwr_qpd.product_code as w3_product_code
          from STG_MT__UWR_QPD_RSKL_RSKP_RL_PV b
          left join STG_MT__UWR_QPD_RSKL_RSKP uwr_qpd_rskl_rskp
              on uwr_qpd_rskl_rskp.record_hash = b.parent_record_hash
          left join STG_MT__UWR_QPD_RSKL uwr_qpd_rskl
              on uwr_qpd_rskl.record_hash = uwr_qpd_rskl_rskp.parent_record_hash
          left join STG_MT__UWR_QPD uwr_qpd
              on uwr_qpd.record_hash = uwr_qpd_rskl.parent_record_hash
     )) n
order by resolver;

-- Policy document: FOREIGN_KEY is POLICY_DETAILS.QUOTATION_NUMBER (user). Expect fk_not_quotation_number = 0.
-- max_rows_per_fk = 1 means the FOREIGN_KEY join to UWR_POL (w0_policy_number walks) does not copy rows.
select count(*) as policy_rows, count(distinct foreign_key) as fks, max(n) as max_rows_per_fk,
       count_if(nullif(trim(foreign_key), '') is distinct from quotation_number) as fk_not_quotation_number,
       count_if(nullif(trim(foreign_key), '') is distinct from policy_number) as fk_not_policy_number
from (select foreign_key, quotation_number, policy_number, count(*) over (partition by foreign_key) as n
      from STG_MT__UWR_POL);

-- Quote document: is UWR_QPD.POLICY_QUOTE_NUMBER the FOREIGN_KEY too? If fk_not_quote_number = 0, the
-- w0_policy_quote_number walks can become foreign_key (like the claim number walks).
select count(*) as quote_rows, count(distinct foreign_key) as fks, max(n) as max_rows_per_fk,
       count_if(nullif(trim(foreign_key), '') is distinct from policy_quote_number) as fk_not_quote_number
from (select foreign_key, policy_quote_number, count(*) over (partition by foreign_key) as n
      from STG_MT__UWR_QPD);
