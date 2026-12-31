---  Q1 cleaning data ---

create table complaints_raw_backup as select * from complaints_raw ; 

alter table complaints_raw 
  RENAME COLUMN `Sub-product` TO Sub_product,
  RENAME COLUMN `Sub-issue` TO Sub_issue,
  RENAME COLUMN `ZIP code` TO ZIP_code,
  RENAME COLUMN `Submitted via` TO Submitted_via,
  RENAME COLUMN `Date sent to company` TO Date_sent_to_company,
  RENAME COLUMN `Company response to consumer` TO Company_response,
  RENAME COLUMN `Timely response?` TO Timely_response,
  RENAME COLUMN `Complaint ID` TO Complaint_ID; ; 
  
alter table complaints_raw rename column `Company public response` to company_public_response ; 

SELECT COUNT(*) AS total_rows,
  SUM(issue IS NULL) AS null_issues,
  SUM(sub_issue IS NULL) AS null_sub_issues,
  SUM(zip_code IS NULL) AS null_zip_code,
  SUM(product IS NULL) AS null_product,
  SUM(sub_product IS NULL) AS null_sub_product,
  SUM(date_received IS NULL) AS null_date_received,
  SUM(company_public_response IS NULL) AS null_company_public_response,
  SUM(company IS NULL) AS null_company,
  SUM(state IS NULL) AS null_state,
  SUM(tags IS NULL) AS null_tags,
  SUM(submitted_via IS NULL) AS null_submitted_via,
  SUM(date_sent_to_company IS NULL) AS null_date_sent_to_company,
  SUM(company_response IS NULL) AS null_company_response,
  SUM(timely_response IS NULL) AS null_timely_response,
  SUM(complaint_id IS NULL) AS null_complaint_id
FROM complaints_raw;

SET SQL_SAFE_UPDATES = 0;

update complaints_raw set product=trim(product), sub_product=trim(sub_product) , 
issue=trim(issue), sub_issue=trim(sub_issue),company_public_response=trim(company_public_response),
company=trim(company) , state=trim(state), zip_code=trim(zip_code), tags=trim(tags) , 
submitted_via=trim(submitted_via) , company_response=trim(company_response) , timely_response=trim(timely_response) ; 

UPDATE complaints_raw
SET date_received = LEFT(date_received, 10),
    date_sent_to_company = LEFT(date_sent_to_company, 10);

ALTER TABLE complaints_raw
  MODIFY date_received DATE,
  MODIFY date_sent_to_company DATE;
  
select date_received , date_sent_to_company from complaints_raw ; 

select count(*) as total_rows , count(complaint_ID) as unique_ID from complaints_raw; --- no duplicates---

select company_public_response from complaints_raw where company_public_response='none' ; 

update complaints_raw set company_public_response ='not responded' 
where company_public_response ='none';

update complaints_raw set tags='no tags' where tags='none' ; 

select tags from complaints_raw ; 