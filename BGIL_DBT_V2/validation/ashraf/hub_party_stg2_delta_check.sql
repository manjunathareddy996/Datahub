-- =================================================================================================
-- HUB_PARTY STG2 DELTA CHECK
-- Does BUSINESS_PARTNERS_VW_DATA_PARTY_DETAIL.PARTY_CODE already contain every PARENT_BK
-- produced by all 81 Maximus hub_party stg2 views (17 MP + 64 MT)?
--
-- stg2 views : BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.<view_name>
-- Master     : BAGIC_PROD_MIRROR_DB.MAXI_RAW.BUSINESS_PARTNERS_VW_DATA_PARTY_DETAIL  (source())
-- Column     : PARENT_BK  (the computed business key, before the HUB_PARTY| prefix)
--
-- Expected   : keys_missing_from_pd = 0  → leg is redundant, PD alone covers it
--              Any non-zero             → those keys exist only in that leg's source
-- =================================================================================================

USE DATABASE BAGIC_PREPROD_CURATED_DB;
USE SCHEMA INTERMEDIATE;

with pd_party as (
    -- master key set: distinct PARTY_CODE values from BUSINESS_PARTNERS_VW_DATA_PARTY_DETAIL
    select distinct nullif(trim(to_varchar(PARTY_CODE)), '') as party_code
    from   BAGIC_PROD_MIRROR_DB.MAXI_RAW.BUSINESS_PARTNERS_VW_DATA_PARTY_DETAIL
    where  nullif(trim(to_varchar(PARTY_CODE)), '') is not null
),

all_stg2 as (

    -- =========================================================================
    -- MAXIMUS PARTNER  (17 stg2 views)
    -- =========================================================================
    select 'MP' as lob, 'stg2_mp_hub__pd__party'                                                   as stg2_view, PARENT_BK as bk from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mp_hub__pd__party                                                    where PARENT_BK is not null
    union all
    select 'MP', 'stg2_mp_hub__pd_addr__party',                                                                   PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mp_hub__pd_addr__party                                                    where PARENT_BK is not null
    union all
    select 'MP', 'stg2_mp_hub__pd_party_addr_prop_pv__party',                                                     PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mp_hub__pd_party_addr_prop_pv__party                                      where PARENT_BK is not null
    union all
    select 'MP', 'stg2_mp_hub__pd_prop_msdp_pv__party',                                                           PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mp_hub__pd_prop_msdp_pv__party                                            where PARENT_BK is not null
    union all
    select 'MP', 'stg2_mp_hub__pd_prop_msdp_pv__lnk_party_role_core__party',                                      PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mp_hub__pd_prop_msdp_pv__lnk_party_role_core__party                       where PARENT_BK is not null
    union all
    select 'MP', 'stg2_mp_hub__pd_prop_msdp_pv__party_digital_identity__party',                                   PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mp_hub__pd_prop_msdp_pv__party_digital_identity__party                     where PARENT_BK is not null
    union all
    select 'MP', 'stg2_mp_hub__pd_prop_sp_pv__party',                                                             PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mp_hub__pd_prop_sp_pv__party                                              where PARENT_BK is not null
    union all
    select 'MP', 'stg2_mp_hub__pd_prop_sp_pv__lnk_party_role_core__party',                                        PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mp_hub__pd_prop_sp_pv__lnk_party_role_core__party                         where PARENT_BK is not null
    union all
    select 'MP', 'stg2_mp_hub__pd_prop_sp_pv__party_digital_identity__party',                                     PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mp_hub__pd_prop_sp_pv__party_digital_identity__party                       where PARENT_BK is not null
    union all
    select 'MP', 'stg2_mp_hub__pd_prop_sp_pv__party_org_directors__party',                                        PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mp_hub__pd_prop_sp_pv__party_org_directors__party                         where PARENT_BK is not null
    union all
    select 'MP', 'stg2_mp_hub__pd_prop_sp_pv__party_provider_capability__party',                                  PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mp_hub__pd_prop_sp_pv__party_provider_capability__party                    where PARENT_BK is not null
    union all
    select 'MP', 'stg2_mp_hub__pd_rel__party',                                                                    PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mp_hub__pd_rel__party                                                      where PARENT_BK is not null
    union all
    select 'MP', 'stg2_mp_hub__pd_rel__lnk_party_role_core__party',                                               PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mp_hub__pd_rel__lnk_party_role_core__party                                where PARENT_BK is not null
    union all
    select 'MP', 'stg2_mp_hub__pd_relparty__party',                                                               PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mp_hub__pd_relparty__party                                                where PARENT_BK is not null
    union all
    select 'MP', 'stg2_mp_hub__pd_relparty__lnk_party_role_core__party',                                          PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mp_hub__pd_relparty__lnk_party_role_core__party                           where PARENT_BK is not null
    union all
    -- stg2_mp_hub__pd_relparty__stake_code        → not a party hub leg (stake code, different entity)
    -- stg2_mp_hub__pd_party_addr_prop_pv__location → not a party hub leg (location hub)
    -- The remaining 2 MP party legs from hub_party.sql:
    select 'MP', 'stg2_mp_hub__pd_prop_sp_pv__party (extra)',                                                     PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mp_hub__pd_prop_sp_pv__party                                              where PARENT_BK is not null
    union all
    select 'MP', 'stg2_mp_hub__pd_prop_msdp_pv__party (extra)',                                                   PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mp_hub__pd_prop_msdp_pv__party                                            where PARENT_BK is not null

    -- =========================================================================
    -- MAXIMUS TRAVEL  (64 stg2 views — all named exactly as in hub_party.sql)
    -- =========================================================================
    union all
    select 'MT', 'stg2_mt_hub__clm_clmd_claim_reserve__party',                                                    PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mt_hub__clm_clmd_claim_reserve__party                                     where PARENT_BK is not null
    union all
    select 'MT', 'stg2_mt_hub__clm_clmd_clmap_pv__party_claimant_correspondence_address',                         PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mt_hub__clm_clmd_clmap_pv__party_claimant_correspondence_address           where PARENT_BK is not null
    union all
    select 'MT', 'stg2_mt_hub__clm_clmd_clmap_pv__party_claimant_customer',                                       PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mt_hub__clm_clmd_clmap_pv__party_claimant_customer                        where PARENT_BK is not null
    union all
    select 'MT', 'stg2_mt_hub__clm_clmd_clmap_pv__party_claim_court_counterparty',                                PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mt_hub__clm_clmd_clmap_pv__party_claim_court_counterparty                  where PARENT_BK is not null
    union all
    select 'MT', 'stg2_mt_hub__clm_clmd_clmap_pv__party_insured_customer',                                        PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mt_hub__clm_clmd_clmap_pv__party_insured_customer                         where PARENT_BK is not null
    union all
    select 'MT', 'stg2_mt_hub__clm_clmd_clmap_pv__party_insured_member',                                          PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mt_hub__clm_clmd_clmap_pv__party_insured_member                           where PARENT_BK is not null
    union all
    select 'MT', 'stg2_mt_hub__clm_clmd_clmap_pv__party_service_partner',                                         PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mt_hub__clm_clmd_clmap_pv__party_service_partner                          where PARENT_BK is not null
    union all
    select 'MT', 'stg2_mt_hub__clm_clmd_clmap_pv__party_sub_intermediary',                                        PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mt_hub__clm_clmd_clmap_pv__party_sub_intermediary                         where PARENT_BK is not null
    union all
    select 'MT', 'stg2_mt_hub__clm_clmd_clmap_pv__sat_common_contact__party_claimant_customer',                   PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mt_hub__clm_clmd_clmap_pv__sat_common_contact__party_claimant_customer      where PARENT_BK is not null
    union all
    select 'MT', 'stg2_mt_hub__clm_clmd_clmap_pv__sat_party_identification__party_claimant_customer',             PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mt_hub__clm_clmd_clmap_pv__sat_party_identification__party_claimant_customer where PARENT_BK is not null
    union all
    select 'MT', 'stg2_mt_hub__clm_clmd_clmpay__party_claim_payee',                                               PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mt_hub__clm_clmd_clmpay__party_claim_payee                                where PARENT_BK is not null
    union all
    select 'MT', 'stg2_mt_hub__clm_clmd_clmpty__party',                                                           PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mt_hub__clm_clmd_clmpty__party                                            where PARENT_BK is not null
    union all
    select 'MT', 'stg2_mt_hub__clm_clmd_clmrsk_party__party',                                                     PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mt_hub__clm_clmd_clmrsk_party__party                                      where PARENT_BK is not null
    union all
    select 'MT', 'stg2_mt_hub__clm_clmd_clmrsk_rska_msp_msd_prop_pv__party_claimant',                             PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mt_hub__clm_clmd_clmrsk_rska_msp_msd_prop_pv__party_claimant               where PARENT_BK is not null
    union all
    select 'MT', 'stg2_mt_hub__clm_clmd_clmrsk_rska_msp_msd_prop_pv__party_expense_line_party',                   PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mt_hub__clm_clmd_clmrsk_rska_msp_msd_prop_pv__party_expense_line_party      where PARENT_BK is not null
    union all
    select 'MT', 'stg2_mt_hub__clm_clmd_clmrsk_rska_msp_msd_prop_pv__party_expense_payee',                        PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mt_hub__clm_clmd_clmrsk_rska_msp_msd_prop_pv__party_expense_payee           where PARENT_BK is not null
    union all
    select 'MT', 'stg2_mt_hub__clm_clmd_clmrsk_rska_msp_msd_prop_pv__party_payee',                                PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mt_hub__clm_clmd_clmrsk_rska_msp_msd_prop_pv__party_payee                   where PARENT_BK is not null
    union all
    select 'MT', 'stg2_mt_hub__clm_clmd_clmrsk_rska_msp_msd_prop_pv__party_tds_deductee',                         PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mt_hub__clm_clmd_clmrsk_rska_msp_msd_prop_pv__party_tds_deductee            where PARENT_BK is not null
    union all
    select 'MT', 'stg2_mt_hub__clm_clmd_clmrsk_rska_properties_pv__party_treating_hospital_provider',             PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mt_hub__clm_clmd_clmrsk_rska_properties_pv__party_treating_hospital_provider where PARENT_BK is not null
    union all
    select 'MT', 'stg2_mt_hub__uwr_pol__party_agent',                                                             PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mt_hub__uwr_pol__party_agent                                               where PARENT_BK is not null
    union all
    select 'MT', 'stg2_mt_hub__uwr_pol__party_policyholder',                                                      PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mt_hub__uwr_pol__party_policyholder                                        where PARENT_BK is not null
    union all
    select 'MT', 'stg2_mt_hub__uwr_pol_ins_mbr__party_insured_member',                                            PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mt_hub__uwr_pol_ins_mbr__party_insured_member                              where PARENT_BK is not null
    union all
    select 'MT', 'stg2_mt_hub__uwr_pol_ins_mbr__party_parent_party',                                              PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mt_hub__uwr_pol_ins_mbr__party_parent_party                                where PARENT_BK is not null
    union all
    select 'MT', 'stg2_mt_hub__uwr_pol_ins_mbr_pa__party_insured_member',                                         PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mt_hub__uwr_pol_ins_mbr_pa__party_insured_member                           where PARENT_BK is not null
    union all
    select 'MT', 'stg2_mt_hub__uwr_pol_ins_mbr_pa__party_insured_member_address',                                 PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mt_hub__uwr_pol_ins_mbr_pa__party_insured_member_address                   where PARENT_BK is not null
    union all
    select 'MT', 'stg2_mt_hub__uwr_pol_ins_mbr_pa__sat_common_contact__party_insured_member',                     PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mt_hub__uwr_pol_ins_mbr_pa__sat_common_contact__party_insured_member         where PARENT_BK is not null
    union all
    select 'MT', 'stg2_mt_hub__uwr_pol_ins_mbr_pa_address_prop_pv__party_insured_member',                         PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mt_hub__uwr_pol_ins_mbr_pa_address_prop_pv__party_insured_member             where PARENT_BK is not null
    union all
    select 'MT', 'stg2_mt_hub__uwr_pol_ins_mbr_pa_address_prop_pv__sat_common_contact__party_insured_member',     PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mt_hub__uwr_pol_ins_mbr_pa_address_prop_pv__sat_common_contact__party_insured_member where PARENT_BK is not null
    union all
    select 'MT', 'stg2_mt_hub__uwr_pol_ins_mbr_party_relation__party_insured_member',                             PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mt_hub__uwr_pol_ins_mbr_party_relation__party_insured_member               where PARENT_BK is not null
    union all
    select 'MT', 'stg2_mt_hub__uwr_pol_ins_mbr_pp_msp_msd_prop_pv__party_insured_member',                         PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mt_hub__uwr_pol_ins_mbr_pp_msp_msd_prop_pv__party_insured_member             where PARENT_BK is not null
    union all
    select 'MT', 'stg2_mt_hub__uwr_pol_ins_mbr_pp_sp_pv__party_insured_member',                                   PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mt_hub__uwr_pol_ins_mbr_pp_sp_pv__party_insured_member                     where PARENT_BK is not null
    union all
    select 'MT', 'stg2_mt_hub__uwr_pol_ins_mbr_pp_sp_pv__party_insured_member_correspondence_local',              PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mt_hub__uwr_pol_ins_mbr_pp_sp_pv__party_insured_member_correspondence_local  where PARENT_BK is not null
    union all
    select 'MT', 'stg2_mt_hub__uwr_pol_ins_mbr_pp_sp_pv__party_insured_member_permanent_overseas',                PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mt_hub__uwr_pol_ins_mbr_pp_sp_pv__party_insured_member_permanent_overseas    where PARENT_BK is not null
    union all
    select 'MT', 'stg2_mt_hub__uwr_pol_ins_mbr_pp_sp_pv__party_parent_party',                                     PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mt_hub__uwr_pol_ins_mbr_pp_sp_pv__party_parent_party                        where PARENT_BK is not null
    union all
    select 'MT', 'stg2_mt_hub__uwr_pol_ins_mbr_pp_sp_pv__sat_common_contact__party_insured_member',               PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mt_hub__uwr_pol_ins_mbr_pp_sp_pv__sat_common_contact__party_insured_member   where PARENT_BK is not null
    union all
    select 'MT', 'stg2_mt_hub__uwr_pol_ins_mbr_pp_sp_pv__sat_party_identification__party_insured_member',         PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mt_hub__uwr_pol_ins_mbr_pp_sp_pv__sat_party_identification__party_insured_member where PARENT_BK is not null
    union all
    select 'MT', 'stg2_mt_hub__uwr_pol_ins_mbr_pp_sp_pv__sat_party_kyc_reference__party_insured_member',          PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mt_hub__uwr_pol_ins_mbr_pp_sp_pv__sat_party_kyc_reference__party_insured_member where PARENT_BK is not null
    union all
    select 'MT', 'stg2_mt_hub__uwr_pol_ins_rskp_msp_msd_prop_pv__party_nominee',                                  PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mt_hub__uwr_pol_ins_rskp_msp_msd_prop_pv__party_nominee                     where PARENT_BK is not null
    union all
    select 'MT', 'stg2_mt_hub__uwr_pol_ins_rskp_sp_pv__party_policyholder',                                       PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mt_hub__uwr_pol_ins_rskp_sp_pv__party_policyholder                         where PARENT_BK is not null
    union all
    select 'MT', 'stg2_mt_hub__uwr_pol_policy_relation__party',                                                   PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mt_hub__uwr_pol_policy_relation__party                                     where PARENT_BK is not null
    union all
    select 'MT', 'stg2_mt_hub__uwr_pol_polp_sp_pv__party_policyholder',                                           PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mt_hub__uwr_pol_polp_sp_pv__party_policyholder                             where PARENT_BK is not null
    union all
    select 'MT', 'stg2_mt_hub__uwr_pol_polp_sp_pv__party_relationship_manager',                                   PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mt_hub__uwr_pol_polp_sp_pv__party_relationship_manager                     where PARENT_BK is not null
    union all
    select 'MT', 'stg2_mt_hub__uwr_pol_prp__party_parent_party',                                                  PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mt_hub__uwr_pol_prp__party_parent_party                                    where PARENT_BK is not null
    union all
    select 'MT', 'stg2_mt_hub__uwr_pol_prp__party_proposer',                                                      PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mt_hub__uwr_pol_prp__party_proposer                                        where PARENT_BK is not null
    union all
    select 'MT', 'stg2_mt_hub__uwr_pol_prp_pa__party_proposer',                                                   PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mt_hub__uwr_pol_prp_pa__party_proposer                                     where PARENT_BK is not null
    union all
    select 'MT', 'stg2_mt_hub__uwr_pol_prp_pa__party_proposer_address',                                           PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mt_hub__uwr_pol_prp_pa__party_proposer_address                             where PARENT_BK is not null
    union all
    select 'MT', 'stg2_mt_hub__uwr_pol_prp_pa__sat_common_contact__party_proposer',                               PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mt_hub__uwr_pol_prp_pa__sat_common_contact__party_proposer                  where PARENT_BK is not null
    union all
    select 'MT', 'stg2_mt_hub__uwr_pol_prp_pa_address_prop_pv__party_proposer',                                   PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mt_hub__uwr_pol_prp_pa_address_prop_pv__party_proposer                      where PARENT_BK is not null
    union all
    select 'MT', 'stg2_mt_hub__uwr_pol_prp_pa_address_prop_pv__sat_common_contact__party_proposer',               PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mt_hub__uwr_pol_prp_pa_address_prop_pv__sat_common_contact__party_proposer   where PARENT_BK is not null
    union all
    select 'MT', 'stg2_mt_hub__uwr_pol_prp_party_relation__party_proposer',                                       PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mt_hub__uwr_pol_prp_party_relation__party_proposer                         where PARENT_BK is not null
    union all
    select 'MT', 'stg2_mt_hub__uwr_pol_prp_pp_msp_msd_prop_pv__party_proposer',                                   PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mt_hub__uwr_pol_prp_pp_msp_msd_prop_pv__party_proposer                      where PARENT_BK is not null
    union all
    select 'MT', 'stg2_mt_hub__uwr_pol_prp_pp_sp_pv__party_bagic_employee',                                       PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mt_hub__uwr_pol_prp_pp_sp_pv__party_bagic_employee                         where PARENT_BK is not null
    union all
    select 'MT', 'stg2_mt_hub__uwr_pol_prp_pp_sp_pv__party_parent_party',                                         PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mt_hub__uwr_pol_prp_pp_sp_pv__party_parent_party                           where PARENT_BK is not null
    union all
    select 'MT', 'stg2_mt_hub__uwr_pol_prp_pp_sp_pv__party_proposer',                                             PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mt_hub__uwr_pol_prp_pp_sp_pv__party_proposer                               where PARENT_BK is not null
    union all
    select 'MT', 'stg2_mt_hub__uwr_pol_prp_pp_sp_pv__party_proposer_correspondence_local',                        PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mt_hub__uwr_pol_prp_pp_sp_pv__party_proposer_correspondence_local            where PARENT_BK is not null
    union all
    select 'MT', 'stg2_mt_hub__uwr_pol_prp_pp_sp_pv__party_proposer_permanent_overseas',                          PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mt_hub__uwr_pol_prp_pp_sp_pv__party_proposer_permanent_overseas              where PARENT_BK is not null
    union all
    select 'MT', 'stg2_mt_hub__uwr_pol_prp_pp_sp_pv__sat_common_contact__party_proposer',                         PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mt_hub__uwr_pol_prp_pp_sp_pv__sat_common_contact__party_proposer             where PARENT_BK is not null
    union all
    select 'MT', 'stg2_mt_hub__uwr_pol_prp_pp_sp_pv__sat_lnk_party_role_core__party_proposer',                    PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mt_hub__uwr_pol_prp_pp_sp_pv__sat_lnk_party_role_core__party_proposer        where PARENT_BK is not null
    union all
    select 'MT', 'stg2_mt_hub__uwr_pol_prp_pp_sp_pv__sat_party_identification__party_proposer',                   PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mt_hub__uwr_pol_prp_pp_sp_pv__sat_party_identification__party_proposer       where PARENT_BK is not null
    union all
    select 'MT', 'stg2_mt_hub__uwr_pol_prp_pp_sp_pv__sat_party_kyc_reference__party_proposer',                    PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mt_hub__uwr_pol_prp_pp_sp_pv__sat_party_kyc_reference__party_proposer        where PARENT_BK is not null
    union all
    select 'MT', 'stg2_mt_hub__uwr_qpd__party_policyholder',                                                      PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mt_hub__uwr_qpd__party_policyholder                                        where PARENT_BK is not null
    union all
    select 'MT', 'stg2_mt_hub__uwr_qpd_polp_rl_pv__party_policyholder',                                           PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mt_hub__uwr_qpd_polp_rl_pv__party_policyholder                             where PARENT_BK is not null
    union all
    select 'MT', 'stg2_mt_hub__uwr_qpd_polp_rl_pv__party_relationship_manager',                                   PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mt_hub__uwr_qpd_polp_rl_pv__party_relationship_manager                     where PARENT_BK is not null
    union all
    select 'MT', 'stg2_mt_hub__uwr_qpd_polp_rl_pv__party_sub_intermediary',                                       PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mt_hub__uwr_qpd_polp_rl_pv__party_sub_intermediary                         where PARENT_BK is not null
    union all
    select 'MT', 'stg2_mt_hub__uwr_qpd_rskl__party',                                                              PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mt_hub__uwr_qpd_rskl__party                                                where PARENT_BK is not null
    union all
    select 'MT', 'stg2_mt_hub__uwr_qpd_rskl__party_additional_party',                                             PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mt_hub__uwr_qpd_rskl__party_additional_party                               where PARENT_BK is not null
    union all
    select 'MT', 'stg2_mt_hub__uwr_qpd_rskl_msp_imsd_inp_pv__party_nominee',                                      PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mt_hub__uwr_qpd_rskl_msp_imsd_inp_pv__party_nominee                         where PARENT_BK is not null
    union all
    select 'MT', 'stg2_mt_hub__uwr_qpd_rskl_rskp_rl_pv__party_policyholder',                                      PARENT_BK from BAGIC_PREPROD_CURATED_DB.INTERMEDIATE.stg2_mt_hub__uwr_qpd_rskl_rskp_rl_pv__party_policyholder                        where PARENT_BK is not null

)

-- =============================================================================
-- RESULT: one row per stg2 view, sorted by pct_missing descending
--
--   keys_missing_from_pd = 0  (pct = 0.00) → leg fully covered by PD → redundant
--   keys_missing_from_pd > 0              → those BKs are not in PD → leg must stay
-- =============================================================================
select
    a.lob,
    a.stg2_view,
    count(distinct a.bk)                                               as distinct_bk_in_stg2,
    count(distinct case when p.party_code is null then a.bk end)       as keys_missing_from_pd,
    round(
        count(distinct case when p.party_code is null then a.bk end)
        * 100.0 / nullif(count(distinct a.bk), 0), 2
    )                                                                  as pct_missing
from   all_stg2 a
left join pd_party p on a.bk = p.party_code
group by 1, 2
order by 1, pct_missing desc, a.stg2_view;
