-- 01_explore.sql
-- Data quality checks on the claims schema (Kaggle Provider Fraud dataset)

-- Check 1.1: duplicate ClaimIDs in inpatient_claims
select "ClaimID" ,COUNT(*)
from claims.inpatient_claims
group by "ClaimID"
having count(*)> 1;
-- Result: 0 rows, no duplicate ClaimIDs

-- Check 1.2: duplicate ClaimIDs in outpatient_claims
select "ClaimID", count(*)
from claims.outpatient_claims 
group by "ClaimID"
having count(*)>1; 
-- Result: 0 rows, no duplicate ClaimIDs


-- Check 1.3: duplicate BeneIDs in beneficiaries
select "BeneID" , count(*)
from claims.beneficiaries
group by "BeneID" 
having count("BeneID")> 1;
-- Result: 0 rows, no duplicate BeneIDs


-- Check 1.4: duplicate Provider in providers
select "provider", count(*) as times_appearing
from claims.providers 
group by "provider" 
having count("provider") > 1;
-- Result: 0 rows, no duplicate 

--===============

--Check missing data

--Check 2.1 table:providers
select sum( case when "provider" is null or "provider"= '' then 1 else 0 end) as missing_provider
from claims.providers ;
-- Result: 0 missing 

-- Check 2.2 table:beneficiaries
select sum( case when "BeneID" is null or "BeneID" = '' then 1 else 0 end) as missing_Beneid, sum( case when "DOB" is null then 1 else 0 end) as missing_dob
from claims.beneficiaries ;
-- Result: 0 missing in both columns

-- Check 2.3 table: inpatient_claims
select sum( case when "BeneID"is null or "BeneID" = '' then 1 else 0 end) as missing_Beneid,
sum (case when "ClaimID" is null or "ClaimID" = '' then 1 else 0 end) as missing_clmid,
sum( case when "Provider" is null or "Provider" = '' then 1 else 0 end) as missing_provider,
sum (case when "ClaimStartDt" is null then 1 else 0 end) as missing_startdt,
sum ( case when "InscClaimAmtReimbursed" is null then 1 else 0 end) as missing_reimbursed
from claims.inpatient_claims; 
-- Result: 0 missing in all five columns

-- Check 2.4 table: outpatient_claims
select sum( case when "BeneID"is null or "BeneID" = '' then 1 else 0 end) as missing_Beneid,
sum (case when "ClaimID" is null or "ClaimID" = '' then 1 else 0 end) as missing_clmid,
sum( case when "Provider" is null or "Provider" = '' then 1 else 0 end) as missing_provider,
sum (case when "ClaimStartDt" is null then 1 else 0 end) as missing_startdt,
sum ( case when "InscClaimAmtReimbursed" is null then 1 else 0 end) as missing_reimbursed
from claims.outpatient_claims;
-- Result: 0 missing in all five columns
  --================================

-- Orphen check for "Is every patient on a claim actually in our member list?"
with all_claims as (
select "ClaimID" as claimid, "BeneID" as beneid from claims.outpatient_claims 
union all 
select "ClaimID" as claimid, "BeneID" as beneid from claims.inpatient_claims)
select a."claimid" , b."BeneID"
from all_claims as a
left join claims.beneficiaries as b ON a."beneid" = b."BeneID"
where b."BeneID" is null
;
-- Result: 0 rows, every claim's BeneID exists in beneficiaries (no orphans)

--The provider orphan check: "Is every provider on a claim actually in our provider list?"

with all_providers as ( 
select "ClaimID", "Provider" from claims.inpatient_claims 
union all 
select "ClaimID", "Provider" from claims.outpatient_claims)
select "Provider" , "ClaimID"
from all_providers as a
left join claims.providers as b on a."Provider" = b."provider"
where b."provider" is null;
-- Result: 0 rows, every provider on a claim exists in providers (no orphans)




