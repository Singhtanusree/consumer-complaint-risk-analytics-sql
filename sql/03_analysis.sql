---  Q2: Monthly complaint trend (with month-over-month change) ---

SELECT DATE_FORMAT(date_received, '%Y-%m') AS month_label,
       COUNT(*) AS complaints
FROM complaints_raw
GROUP BY DATE_FORMAT(date_received, '%Y-%m')
ORDER BY month_label;


WITH monthly AS (
  SELECT DATE_FORMAT(date_received, '%Y-%m') AS month_label,
         COUNT(*)                            AS complaints,
         COUNT(DISTINCT date_received)       AS days_in_data
  FROM complaints_raw
  GROUP BY DATE_FORMAT(date_received, '%Y-%m')
),
with_prev AS (
  SELECT month_label, complaints, days_in_data,
         LAG(complaints) OVER (ORDER BY month_label) AS prev_month
  FROM monthly
)
SELECT month_label,
       complaints,
       days_in_data,
       ROUND(complaints / days_in_data, 0)                      AS per_day,
       prev_month,
       complaints - prev_month                                  AS Changee,
       ROUND(100 * (complaints - prev_month) / prev_month, 1)   AS mom_growth_pct
FROM with_prev
ORDER BY month_label;

---  Q3: Which companies cause most complaints (Pareto) --- 
SELECT company, COUNT(*) AS complaints
FROM complaints_raw
GROUP BY company
ORDER BY complaints DESC;

WITH company_counts AS (
  SELECT company, COUNT(*) AS complaints
  FROM complaints_raw
  GROUP BY company
)
SELECT ROW_NUMBER() OVER (ORDER BY complaints DESC, company)  AS company_rank,
       company,
       complaints,
       ROUND(100 * complaints / SUM(complaints) OVER (), 2)   AS pct_of_total,
       ROUND(100 * SUM(complaints) OVER (ORDER BY complaints DESC, company)
             / SUM(complaints) OVER (), 2)                    AS cumulative_pct
FROM company_counts
ORDER BY complaints DESC, company;

WITH company_counts AS (
  SELECT company, COUNT(*) AS complaints
  FROM complaints_raw
  GROUP BY company
),
ranked AS (
  SELECT company, complaints,
         100 * SUM(complaints) OVER (ORDER BY complaints DESC, company)
             / SUM(complaints) OVER ()                       AS cum_pct,
         100 * complaints / SUM(complaints) OVER ()          AS own_pct
  FROM company_counts
)
SELECT COUNT(*)                                   AS companies_to_reach_80pct,
       (SELECT COUNT(*) FROM company_counts)      AS total_companies
FROM ranked
WHERE cum_pct - own_pct < 80;

--- Q4: Which companies respond late most often? --- 

SELECT COUNT(*)                                       AS complaints,
       SUM(timely_response = 'No')                             AS late,
       ROUND(100 * SUM(timely_response = 'No') / COUNT(*), 2)  AS late_pct
FROM complaints_raw; 


SELECT company,
       COUNT(*)                                       AS complaints,
       SUM(timely_response = 'No')                             AS late,
       ROUND(100 * SUM(timely_response = 'No') / COUNT(*), 2)  AS late_pct
FROM complaints_raw
GROUP BY company
HAVING COUNT(*) >= 500
ORDER BY late_pct DESC, complaints DESC;

--- Q5: Which companies actually help the customer? --- 

select distinct Company_response from complaints_raw ; 

SELECT company_response,
       COUNT(*) AS complaints,
       ROUND(100 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS pct
FROM complaints_raw
GROUP BY company_response
ORDER BY complaints DESC;

SELECT company,
       COUNT(*)                                              AS closed_complaints,
       SUM(company_response = 'Closed with monetary relief')     AS monetary,
       SUM(company_response = 'Closed with non-monetary relief') AS non_monetary,
       ROUND(100 * SUM(company_response IN
             ('Closed with monetary relief',
              'Closed with non-monetary relief')) / COUNT(*), 1) AS relief_pct
FROM complaints_raw
WHERE company_response <> 'In progress'
GROUP BY company
HAVING COUNT(*) >= 500
ORDER BY relief_pct ASC;

SELECT product,
       COUNT(*) AS closed_complaints,
       ROUND(100 * SUM(company_response IN
             ('Closed with monetary relief',
              'Closed with non-monetary relief')) / COUNT(*), 1) AS relief_pct,
       ROUND(100 * SUM(company_response = 'Closed with monetary relief') / COUNT(*), 1) AS money_back_pct
FROM complaints_raw
WHERE company_response <> 'In progress'
GROUP BY product
ORDER BY relief_pct DESC;

--- Q6: What are the top 3 problems inside each product? ---

SELECT product, issue, COUNT(*) AS complaints
FROM complaints_raw
GROUP BY product, issue
ORDER BY product, complaints DESC;


WITH issue_counts AS (
  SELECT product, issue, COUNT(*) AS complaints
  FROM complaints_raw
  GROUP BY product, issue
),
ranked AS (
  SELECT product, issue, complaints,
         DENSE_RANK() OVER (PARTITION BY product
                            ORDER BY complaints DESC)         AS issue_rank,
         ROUND(100 * complaints /
               SUM(complaints) OVER (PARTITION BY product), 1) AS pct_of_product
  FROM issue_counts
)
SELECT product, issue_rank, issue, complaints, pct_of_product
FROM ranked
WHERE issue_rank <= 3
ORDER BY product, issue_rank;

--- Q7: Which companies suddenly got worse? (the spike detector) --- 

SELECT DATE_FORMAT(date_received, '%Y-%m') AS month_label,
       COUNT(*) AS complaints
FROM complaints_raw
WHERE company = 'CAPITAL ONE FINANCIAL CORPORATION'
  AND date_received < '2026-12-01'
GROUP BY DATE_FORMAT(date_received, '%Y-%m')
ORDER BY month_label;

WITH big_companies AS (
  SELECT company
  FROM complaints_raw
  GROUP BY company
  HAVING COUNT(*) >= 500
),
monthly AS (
  SELECT c.company,
         DATE_FORMAT(c.date_received, '%Y-%m') AS month_label,
         COUNT(*)                              AS complaints
  FROM complaints_raw c
  JOIN big_companies b ON b.company = c.company
  WHERE c.date_received < '2026-12-01'
  GROUP BY c.company, DATE_FORMAT(c.date_received, '%Y-%m')
),
with_avg AS (
  SELECT company, month_label, complaints,
         AVG(complaints)   OVER (PARTITION BY company ORDER BY month_label
                                 ROWS BETWEEN 3 PRECEDING AND 1 PRECEDING) AS prev_3m_avg,
         COUNT(complaints) OVER (PARTITION BY company ORDER BY month_label
                                 ROWS BETWEEN 3 PRECEDING AND 1 PRECEDING) AS months_in_window
  FROM monthly
)
SELECT company,
       month_label,
       complaints,
       ROUND(prev_3m_avg, 0)                 AS prev_3m_avg,
       ROUND(complaints / prev_3m_avg, 2)    AS spike_ratio,
       complaints - ROUND(prev_3m_avg, 0)    AS extra_complaints
FROM with_avg
WHERE months_in_window = 3
  AND complaints >= 100
  AND complaints >= 1.5 * prev_3m_avg
ORDER BY spike_ratio DESC;

--- Q8: Who is the highest risk overall? (the risk scorecard) --- 

SELECT company,
       COUNT(*)                                                AS complaints,
       ROUND(100 * SUM(timely_response= 'No') / COUNT(*), 2)           AS late_pct,
       ROUND(100 * SUM(company_response IN
             ('Closed with monetary relief',
              'Closed with non-monetary relief'))
           / SUM(company_response <> 'In progress'), 1)        AS relief_pct
FROM complaints_raw
GROUP BY company
HAVING COUNT(*) >= 500
ORDER BY complaints DESC;


WITH company_stats AS (
  SELECT company,
         COUNT(*)                                     AS complaints,
         100 * SUM(timely_response = 'No') / COUNT(*)          AS late_pct,
         100 * SUM(company_response IN
               ('Closed with monetary relief',
                'Closed with non-monetary relief'))
             / SUM(company_response <> 'In progress') AS relief_pct
  FROM complaints_raw
  GROUP BY company
  HAVING COUNT(*) >= 500
),
scored AS (
  SELECT company, complaints, late_pct, relief_pct,
         NTILE(4) OVER (ORDER BY complaints ASC)  AS volume_score,
         NTILE(4) OVER (ORDER BY late_pct ASC)    AS late_score,
         NTILE(4) OVER (ORDER BY relief_pct DESC) AS relief_score
  FROM company_stats
)
SELECT company,
       complaints,
       ROUND(late_pct, 2)   AS late_pct,
       ROUND(relief_pct, 1) AS relief_pct,
       volume_score, late_score, relief_score,
       volume_score + late_score + relief_score AS risk_score,
       CASE WHEN volume_score + late_score + relief_score >= 10 THEN 'High'
            WHEN volume_score + late_score + relief_score >= 7  THEN 'Medium'
            ELSE 'Low' END                      AS risk_band
FROM scored
ORDER BY risk_score DESC, complaints DESC;
