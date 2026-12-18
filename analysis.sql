-- Sales pipeline analysis (DEMO with synthetic data)
-- Question: which deals close, how fast, and what slows them down?
-- Written for SQLite; MySQL and PostgreSQL need small date-function changes.
-- Table: deals(deal_id, rep, region, created_date, closed_date, stage, amount_usd)

-- 1. Pipeline overview: how many deals, and how they ended
SELECT stage,
       COUNT(*)               AS deals,
       SUM(amount_usd)        AS total_usd,
       ROUND(AVG(amount_usd)) AS avg_deal_usd
FROM deals
GROUP BY stage
ORDER BY deals DESC;

-- 2. Win rate by region (closed deals only)
SELECT region,
       COUNT(*)                                       AS closed_deals,
       SUM(CASE WHEN stage = 'won' THEN 1 ELSE 0 END) AS won,
       ROUND(100.0 * AVG(CASE WHEN stage = 'won' THEN 1.0 ELSE 0 END), 1) AS win_rate_pct
FROM deals
WHERE stage IN ('won', 'lost')
GROUP BY region
ORDER BY win_rate_pct DESC;

-- 3. Win rate and won revenue by rep
SELECT rep,
       region,
       COUNT(*) AS closed_deals,
       ROUND(100.0 * AVG(CASE WHEN stage = 'won' THEN 1.0 ELSE 0 END), 1) AS win_rate_pct,
       SUM(CASE WHEN stage = 'won' THEN amount_usd ELSE 0 END)            AS won_usd
FROM deals
WHERE stage IN ('won', 'lost')
GROUP BY rep, region
ORDER BY win_rate_pct DESC;

-- 4. What slows deals down? Days to close for small vs large deals
WITH closed AS (
    SELECT *,
           julianday(closed_date) - julianday(created_date) AS days_to_close,
           CASE WHEN amount_usd >= 40000 THEN 'large (40k+)' ELSE 'small (<40k)' END AS deal_size
    FROM deals
    WHERE stage IN ('won', 'lost')
)
SELECT deal_size,
       COUNT(*)                  AS closed_deals,
       ROUND(AVG(days_to_close)) AS avg_days_to_close,
       ROUND(100.0 * AVG(CASE WHEN stage = 'won' THEN 1.0 ELSE 0 END), 1) AS win_rate_pct
FROM closed
GROUP BY deal_size;

-- 5. Won revenue by quarter of close
SELECT strftime('%Y', closed_date) || '-Q' || ((CAST(strftime('%m', closed_date) AS INTEGER) + 2) / 3) AS quarter,
       COUNT(*)        AS won_deals,
       SUM(amount_usd) AS won_usd
FROM deals
WHERE stage = 'won'
GROUP BY quarter
ORDER BY quarter;
