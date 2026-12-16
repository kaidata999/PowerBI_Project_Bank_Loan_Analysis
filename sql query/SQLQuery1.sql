create database bank_loan_DB;



select top(10) * from bank_loan_DB.dbo.bank_loan;


select count(id) as total_loan_applications from bank_loan_DB.dbo.bank_loan;

select count(id) as PMTD_total_loan_applications 
from bank_loan_DB.dbo.bank_loan
where month(issue_date) = 11 and year(issue_date) = 2021;


select sum(loan_amount) as MTD_total_funded_amount from bank_loan_DB.dbo.bank_loan
where month(issue_date) = 12 and year(issue_date) = 2021;

select sum(loan_amount) as PMTD_total_funded_amount from bank_loan_DB.dbo.bank_loan
where month(issue_date) = 11 and year(issue_date) = 2021;

select sum(total_payment) as MTD_total_payment_amount from bank_loan_DB.dbo.bank_loan
where month(issue_date) = 12 and year(issue_date) = 2021;

select sum(total_payment) as PMTD_total_payment_amount from bank_loan_DB.dbo.bank_loan
where month(issue_date) = 11 and year(issue_date) = 2021;

select cast(avg(int_rate)*100 as decimal(10,2)) as MTD_AVG_interest_rate from bank_loan_DB.dbo.bank_loan
where month(issue_date) = 12 and year(issue_date) = 2021;


select cast(avg(int_rate)*100 as decimal(10,2)) as PMTD_AVG_interest_rate from bank_loan_DB.dbo.bank_loan
where month(issue_date) = 11 and year(issue_date) = 2021;


select cast(avg(dti) * 100 as decimal(10,2)) as avg_dti from bank_loan_DB.dbo.bank_loan;

select cast(avg(dti) * 100 as decimal(10,2)) as PMTD_avg_dti from bank_loan_DB.dbo.bank_loan
where month(issue_date) = 11 and year(issue_date) = 2021;


select top 10 * from bank_loan_DB.dbo.bank_loan;


select loan_status from bank_loan_DB.dbo.bank_loan;

select cast((count(case when loan_status = 'Fully Paid' or loan_status = 'Current' then id end)*1.00/count(id)) as decimal(10,2)) as good_loan_percentage
from bank_loan_DB.dbo.bank_loan;

select count(id) as good_loan_applications from bank_loan_DB.dbo.bank_loan
where loan_status = 'Fully Paid' or loan_status = 'Current';


select sum(loan_amount) as good_loan_funded_amount from bank_loan_DB.dbo.bank_loan
where loan_status = 'Fully Paid' or loan_status = 'Current';


select sum(total_payment) as good_loan_received_amount from bank_loan_DB.dbo.bank_loan
where loan_status = 'Fully Paid' or loan_status = 'Current';

select 
	(count(case when loan_status = 'Charged off' Then id end) * 100.00 / count(id)) as bad_loan_percentage
from bank_loan_DB.dbo.bank_loan;



select count(id) as bad_loan_count
from bank_loan_DB.dbo.bank_loan
where loan_status = 'Charged off';

select sum(loan_amount) as bad_loan_funded_amount
from bank_loan_DB.dbo.bank_loan
where loan_status = 'Charged off';

select sum(total_payment) as bad_loan_amount_received
from bank_loan_DB.dbo.bank_loan
where loan_status = 'Charged off';


select 
	loan_status,
	count(id) as total_loan_applications,
	sum(total_payment) as total_amount_received,
	sum(loan_amount) as total_funded_amount,
	avg(int_rate * 100) as interest_rate,
	avg(dti * 100) as dti
from 
	bank_loan_DB.dbo.bank_loan
group by loan_status;


select
	loan_status,
	sum(total_payment) as MTD_Total_Amount_Received,
	SUM(loan_amount) as MTD_Total_Founded_Amount
from bank_loan_DB.dbo.bank_loan
where month(issue_date) = 12
group by loan_status;

select 
	month(issue_date) as Month_Number,
	datename(month,issue_date) as Month_Name,
	count(id) as total_loan_applications,
	sum(loan_amount) as total_funded_amount,
	sum(total_payment) as total_received_amount
from bank_loan_DB.dbo.bank_loan
group by month(issue_date), datename(month, issue_date)
order by month(issue_date), datename(month, issue_date);


select 
	address_state,
	count(id) as total_loan_applications,
	sum(loan_amount) as total_funded_amount,
	sum(total_payment) as total_received_amount
from bank_loan_DB.dbo.bank_loan
group by address_state
order by address_state;



select 
	term,
	count(id) as total_loan_applications,
	sum(loan_amount) as total_funded_amount,
	sum(total_payment) as total_received_amount
from bank_loan_DB.dbo.bank_loan
group by term
order by term;


select 
	term,
	count(id) as total_loan_applications,
	sum(loan_amount) as total_funded_amount,
	sum(total_payment) as total_received_amount
from bank_loan_DB.dbo.bank_loan
group by term
order by term;


select 
	emp_length,
	count(id) as Total_Loan_Applications,
	sum(loan_amount) as Total_Funded_Amount,
	sum(total_payment) as Total_Received_Amount
from bank_loan_DB.dbo.bank_loan
group by emp_length
order by emp_length;

select 
	purpose,
	count(id) as Total_Loan_Applications,
	sum(loan_amount) as Total_Funded_Amount,
	sum(total_payment) as Total_Received_Amount
from bank_loan_DB.dbo.bank_loan
group by purpose
order by Total_Loan_Applications desc;


select 
	home_ownership,
	count(id) as Total_Loan_Applications,
	sum(loan_amount) as Total_Funded_Amount,
	sum(total_payment) as Total_Received_Amount
from bank_loan_DB.dbo.bank_loan
group by home_ownership
order by Total_Loan_Applications desc;











