# Bank Loan Analysis: SQL Server + Power BI
 
An end-to-end **bank loan analytics** project. Loan data is loaded into **SQL Server**, where each business KPI is first calculated and validated with SQL. The same KPIs are then rebuilt as **DAX measures** in a **Power BI** report that tracks lending volume, funding, repayments and loan quality, with **Month-to-Date (MTD)** and **Month-over-Month (MoM)** analysis.
 
---
 
## Business Problem
 
The bank needs to monitor the health of its lending portfolio and answer questions such as:
 
| KPI | What it tracks |
|---|---|
| **Total Loan Applications** | Lending demand: total, MTD and MoM change |
| **Total Funded Amount** | Money disbursed as loans: total, MTD and MoM |
| **Total Amount Received** | Repayments collected (cash flow): total, MTD and MoM |
| **Average Interest Rate** | Cost of the lending portfolio: overall, MTD and MoM |
| **Average Debt-to-Income (DTI)** | Borrower financial health: overall, MTD and MoM |
| **Good vs Bad Loans** | Loan quality. *Good* = `Fully Paid` or `Current`; *Bad* = `Charged Off` |
 
---
 
## Architecture
 
```mermaid
flowchart LR
    A[financial_loan.csv<br/>38,576 loans] --> B[(SQL Server<br/>bank_loan_DB.dbo.bank_loan)]
    B --> C[SQL KPI queries<br/>validation layer]
    B --> D[Power BI<br/>semantic model]
    D --> E[DAX measures<br/>MTD / PMTD / MoM]
    E --> F[Report<br/>Summary · Overview]
    C -. cross-check .-> E
```
 
1. **Load**: import the raw CSV into SQL Server (`bank_loan_DB`).
2. **Validate in SQL**: write a SQL query for every KPI. The expected results are documented in `KPIs checking.docx`.
3. **Model in Power BI**: connect to SQL Server, build a Date table and a dedicated measures table.
4. **Rebuild the KPIs in DAX** and **cross-check** them against the SQL results, so the dashboard numbers match the database.
 
---
 
## Dataset
 
| | |
|---|---|
| **File** | `raw_data/financial_loan.csv` |
| **Rows** | 38,576 loans (issued in 2021) |
| **Key fields** | `id`, `issue_date`, `loan_status`, `loan_amount`, `total_payment`, `int_rate`, `dti`, `address_state`, `term`, `emp_length`, `purpose`, `home_ownership`, `grade` |
 
---
 
## Repository Structure
 
```
.
├── raw_data/
│   └── financial_loan.csv           # source data
├── sql query/
│   └── SQLQuery1.sql                 # KPI validation queries (SQL Server)
├── dashboard demo/
│   └── bank_loan_BI_Demo.pbix        # Power BI report
├── Project Note.docx                 # requirements, data model notes, DAX steps
├── KPIs checking.docx                # SQL query results used to validate each KPI
└── Domain Knowledge Doc.docx         # banking / lending domain background
```
 
---
 
## SQL: KPI Validation
 
`SQL Server` queries calculate every KPI before it is built in Power BI. For example:
 
```sql
-- MTD (Dec 2021) vs previous MTD (Nov 2021) funded amount
SELECT SUM(loan_amount) AS MTD_total_funded_amount
FROM bank_loan_DB.dbo.bank_loan
WHERE MONTH(issue_date) = 12 AND YEAR(issue_date) = 2021;
 
-- Good loan percentage
SELECT CAST(COUNT(CASE WHEN loan_status IN ('Fully Paid', 'Current') THEN id END) * 1.00
            / COUNT(id) AS DECIMAL(10,2)) AS good_loan_percentage
FROM bank_loan_DB.dbo.bank_loan;
 
-- Loan status grid
SELECT loan_status,
       COUNT(id)            AS total_loan_applications,
       SUM(total_payment)   AS total_amount_received,
       SUM(loan_amount)     AS total_funded_amount,
       AVG(int_rate * 100)  AS interest_rate,
       AVG(dti * 100)       AS dti
FROM bank_loan_DB.dbo.bank_loan
GROUP BY loan_status;
```
 
The script also covers breakdowns by **month, state, term, employment length, purpose and home ownership**.
 
---
 
## Power BI Data Model
 
- **`bank_loan`**: the fact table, loaded from SQL Server.
- **`Date Table`**: a calculated calendar table covering the range of loan issue dates. It has a many-to-one relationship to `bank_loan[issue_date]`, which makes the time-intelligence functions work.
  ```DAX
  Date Table = CALENDAR(MIN(bank_loan[issue_date]), MAX(bank_loan[issue_date]))
  Month      = FORMAT('Date Table'[Date], "mmmm")
  ```
- **`Key Measures`**: a dedicated table that holds all **28 measures**, so they are easy to find.
- **`Good vs Bad Loan`**: a calculated column that classifies each loan.
  ```DAX
  Good vs Bad Loan =
  SWITCH(TRUE(),
      ISBLANK(bank_loan[loan_status]), "(Blank)",
      bank_loan[loan_status] IN {"Charged Off"}, "Bad Loan",
      bank_loan[loan_status] IN {"Current", "Fully Paid"}, "Good Loan",
      bank_loan[loan_status])
  ```
 
### DAX Measure Pattern
 
Each of the 5 core KPIs uses the same four measures: **Total → MTD → Previous MTD → MoM %**.
 
```DAX
Total Funded Amount        = SUM(bank_loan[loan_amount])
MTD Funded Amount          = CALCULATE(TOTALMTD([Total Funded Amount], 'Date Table'[Date]))
Previous MTD Funded Amount = CALCULATE([Total Funded Amount],
                                       DATESMTD(DATEADD('Date Table'[Date], -1, MONTH)))
MoM Funded Amount          = ([MTD Funded Amount] - [Previous MTD Funded Amount])
                             / [Previous MTD Funded Amount]
```
 
Good/Bad loan measures filter on the calculated column:
 
```DAX
Good Loan %            = DIVIDE(CALCULATE([Total Loan Applications], bank_loan[Good vs Bad Loan] = "Good Loan"),
                                [Total Loan Applications])
Good Loan Funded Amount = CALCULATE([Total Funded Amount], bank_loan[Good vs Bad Loan] = "Good Loan")
```
 
---
 
## Report Pages
 
### 1. Summary
- **KPI cards** for Total Loan Applications, Total Funded Amount, Total Amount Received, Average DTI and Average Interest Rate. Each card shows **Total, MTD and MoM %**.
- **Good Loan vs Bad Loan**: donut charts with the good and bad percentages, plus cards for the application count, funded amount and amount received in each group.
- **Loan Status grid**: total, MTD and averages for each `loan_status`.
- **Slicers**: State, Purpose and Grade.
 
### 2. Overview
- The same KPI header and slicers.
- **Monthly trend** line chart of loan applications by month.
 
---
 
## Tools
**SQL Server (SSMS)** · **T-SQL** · **Power BI Desktop** · **DAX** (time intelligence: `TOTALMTD`, `DATESMTD`, `DATEADD`) · **Data modelling** (star schema, date table)
 
---
 
## Future Enhancements
- **Overview page**: add the remaining planned visuals: a regional filled map by state, a loan term donut chart, bar charts for employment length and loan purpose, and a home ownership treemap.
- **Details page**: a full loan-level grid with drill-through from the Summary and Overview pages.
- **Measure switching**: use **field parameters** so one chart can show applications, funded amount or amount received.
- **Page design**: a consistent theme, page navigation buttons and tooltip pages.
 
---
 
## Acknowledgements
The business requirements, domain knowledge document and dataset come from the **Data Tutorials** bank loan analysis project ([YouTube](https://www.youtube.com/@datatutorials1)). The SQL validation, data model, DAX measures and report were built by me while following the project.
 
