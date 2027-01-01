#Consumer Complaint Risk Analytics (SQL)

**Question:** Which financial companies create the most consumer risk, and where do the problems sit?

I analysed 324,223 consumer complaints from the US CFPB database in MySQL, covering 8 financial products from 1 Jan to 15 Dec 2026.

## What I found
1. **A few companies get most of the complaints.** 59 of 2,235 companies account for 80% of all complaints. The top 3 alone hold 18%.
2. **Late replies are concentrated in a few companies.** The overall late rate is 3.77%, but MOHELA is at 64.7%, FinCo (Current) at 24.0% and Shellpoint Partners at 23.8%.
3. **Relief varies a lot.** About 16.5% of closed complaints end with relief. Block, Nelnet and Robinhood are close to 0%, while Comerica is at 67.6%.
4. **Each product has one main pain point.** For example, 58.6% of checking and savings complaints are about "Managing an account".
5. **Risk scorecard.** Of 82 larger companies, 9 came out High risk. Being big does not automatically mean being risky.

Full write-up: [findings.md](doc/findings.md)

## Charts
![Monthly trend](chart/01_trend.png)
![Top companies](chart/02_pareto.png)
![Risk scorecard](chart/03_risk.png)

## Data
- Source: CFPB Consumer Complaint Database (US government, public domain).
- Products: credit card, checking or savings, money transfer, mortgage, prepaid card, vehicle loan, payday/personal loan, student loan.
- I left out credit reporting and debt collection on purpose. Credit reporting is about 90% of all complaints and would hide everything else.

## The 8 questions I answered
| # | Question | Technique |
|---|----------|-----------|
| 1 | Is the data clean? | Data audit: duplicates, blanks, wrong values |
| 2 | How do complaints change month to month? | LAG, per-day rate |
| 3 | Which companies get the most complaints? | Running total (Pareto) |
| 4 | Who responds late? | Conditional counting, HAVING, CROSS JOIN |
| 5 | Who gives relief? | Rates on closed complaints only |
| 6 | What are the top issues per product? | DENSE_RANK with PARTITION BY |
| 7 | Which companies had sudden spikes? | Moving average of previous 3 months |
| 8 | Which companies are highest risk? | NTILE scoring, CASE WHEN bands |

All queries are in the [sql](sql) folder. Query results are in the [results](results) folder.

## How to run it
1. Download the data from the CFPB website (filter to the 8 products and 2026). The site caps downloads at 100,000 rows, so I downloaded 4 parts.
2. Run `sql/01_setup.sql`. Change the file paths in the `LOAD DATA` lines to where you saved the files.
3. Run `sql/02_quality.sql`, then `sql/03_analysis.sql`.

## Limits
- There are no customer counts, so I rank companies by number of complaints, not complaints per customer.
- December is partial, and the newest complaints are not published yet. So trends use January to November.
- Complaints are claims, not proof that a company did something wrong.
- The cut-offs (500 complaints, 1.5x spike, 3-month window, risk bands, equal weights) are my own choices.
- "Servicer under contract with Federal Student Aid" shows 100% late. This looks like a reporting quirk, so I did not draw conclusions from it.

## About me
Tanushree Singh, BBA Business Analytics, BBDU Lucknow.
linkdin: https://www.linkedin.com/in/tanushree-singh-17835b36b/ 
