CREATE DATABASE churn_analysis;
USE churn_analysis;

select * from customers limit 10;
--overall churn rate analysis--
select 
    COUNT(*) AS total_customers,
    SUM(`Churn flag`) AS churned_customers,
    ROUND(SUM(`Churn flag`)/COUNT(*) * 100, 2) AS churn_rate
from customers;

alter table customers 
rename column `Churn flag` to churn_flag;

select 
count(*) as total_customers,
sum(churn_flag) as churned_customers,
round(sum(churn_flag)/count(*)*100,2) as churn_rate
from customers;

--churn by contract--
select
contract,
count(*) as total_customers,
sum(churn_flag) as churned,
round(sum(churn_flag)/count(*)*100,2) as churn_rate
from customers
group by contract
order by churn_rate desc;

select churn, churn_flag, count(*)
from customers
group by churn, churn_flag;

update customers
set churn_flag = case
when churn = 'yes' then 1
else 0
end;
--churn by contract--

select
contract,
count(*) as total_customers,
sum(churn_flag) as churned,
round(sum(churn_flag)/count(*)*100,2) as churn_rate
from customers
group by contract
order by churn_rate desc;

alter table customers 
rename column `Tenure group` to tenure_group;

select tenure, tenure_group
from customers
limit 20;

select tenure_group, count(*)
from customers
group by tenure_group;

update customers
set tenure_group = case
when tenure <= 12 then '0_1 year'
when tenure <= 24 then '1_2 year'
else '2+_years'
end;
select tenure, tenure_group
from customers
limit 20;

-- churn by tenure group--
select 
tenure_group,
count(*) as total,
sum(churn_flag) as churned,
round(sum(churn_flag)/count(*)*100,2) as churn_rate
from customers
group by tenure_group
order by churn_rate desc;

alter table customers
rename column `Monthly charge group` to monthly_charge_group;

-- churn vs monthly charges--
select
    monthly_charge_group,
    count(*) as total,
    sum(churn_flag) as churned,
    round(sum(churn_flag)/count(*) * 100, 2) as churn_rate
from customers
group by monthly_charge_group
order by churn_rate desc;

--churn by payment method--
select 
paymentMethod,
count(*) as total,
sum(churn_flag) as churned,
round(sum(churn_flag)/count(*) *100,2) as churn_rate
from customers
group by paymentMethod
order by churn_rate desc;

-- high risk segments--
select 
    Contract,
    tenure_group,
    PaymentMethod,
    count(*) as total_customers,
    sum(churn_flag) as churned,
    round(sum(churn_flag)/count(*) * 100, 2) as churn_rate
from customers
group by  Contract, tenure_group, PaymentMethod
having count(*) > 50
order by  churn_rate desc
limit 10;

-- revenue loss due to churn--
select 
    round(sum(case when churn_flag = 1 then MonthlyCharges else 0 end), 2) as monthly_revenue_lost,
    round(sum(case when churn_flag = 1 then MonthlyCharges * 12 else 0 end), 2) as yearly_revenue_lost
from customers;