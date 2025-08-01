/*select * from transactions;
select *from customers;*/


/*-------------------------1-----------------------------*/
WITH monthly_presence AS (
    SELECT
      ID_client,
      DATE_FORMAT(date_new, '%Y-%m') AS mon
    FROM transactions
    WHERE date_new >= '2015-06-01'
      AND date_new <  '2016-06-01'
    GROUP BY ID_client, mon
  ),
  clients_full_year AS (
    SELECT
      ID_client
    FROM monthly_presence
    GROUP BY ID_client
    HAVING COUNT(*) = 12
  ),
  total_stats AS (
    SELECT
      t.ID_client,
      COUNT(*)                      AS total_operations,
      SUM(t.Sum_payment) / COUNT(*) AS avg_check,
      SUM(t.Sum_payment) / 12.0     AS avg_monthly_sum
    FROM transactions t
    WHERE t.date_new >= '2015-06-01'
      AND t.date_new <  '2016-06-01'
      AND t.ID_client IN (SELECT ID_client FROM clients_full_year)
    GROUP BY t.ID_client
  )
SELECT
  ts.ID_client,
  ts.avg_check,
  ts.avg_monthly_sum,
  ts.total_operations
FROM total_stats ts
ORDER BY ts.ID_client;


/*-------------------------2-----------------------------*/
SELECT DATE_FORMAT(date_new, '%Y-%m') AS month, ROUND(AVG(Sum_payment), 2)      
AS avg_check
FROM transactions
WHERE date_new >= '2015-06-01' AND date_new <  '2016-06-01'
GROUP BY month
ORDER BY month;


SELECT ROUND(AVG(monthly_count), 2) AS avg_operations_per_month
FROM (
  SELECT COUNT(*) AS monthly_count
  FROM transactions
  WHERE date_new >= '2015-06-01' AND date_new <  '2016-06-01'
  GROUP BY DATE_FORMAT(date_new, '%Y-%m')
) AS t;

SELECT ROUND(AVG(monthly_clients), 2) AS avg_clients_per_month
FROM (
  SELECT COUNT(DISTINCT ID_client) AS monthly_clients
  FROM transactions
  WHERE date_new >= '2015-06-01' AND date_new <  '2016-06-01'
  GROUP BY DATE_FORMAT(date_new, '%Y-%m')
) AS t;

WITH
  monthly_stats AS (
    SELECT DATE_FORMAT(date_new, '%Y-%m') AS month, COUNT(*) AS monthly_ops, SUM(Sum_payment) AS monthly_sum
    FROM transactions
    WHERE date_new >= '2015-06-01'AND date_new <  '2016-06-01'
    GROUP BY month
  ),
  total_stats AS (
    SELECT COUNT(*) AS total_ops, SUM(Sum_payment) AS total_sum
    FROM transactions
    WHERE date_new >= '2015-06-01' AND date_new <  '2016-06-01'
  )
SELECT ms.month, ms.monthly_ops,
  ROUND(ms.monthly_ops / ts.total_ops * 100, 2) AS pct_ops_of_year,
  ms.monthly_sum,
  ROUND(ms.monthly_sum / ts.total_sum * 100, 2) AS pct_sum_of_year
FROM monthly_stats ms
CROSS JOIN total_stats ts
ORDER BY ms.month;


SELECT ms.month, cu.gender, COUNT(*) AS ops_count, SUM(t.Sum_payment) AS sum_payment,
ROUND(SUM(t.Sum_payment) / ms.monthly_sum * 100, 2) AS pct_expenditure
FROM (
  SELECT DATE_FORMAT(date_new, '%Y-%m') AS month, SUM(Sum_payment) AS monthly_sum
  FROM transactions
  WHERE date_new >= '2015-06-01' AND date_new <  '2016-06-01'
  GROUP BY month
) AS ms
JOIN transactions t ON DATE_FORMAT(t.date_new, '%Y-%m') = ms.month
JOIN customers cu ON t.ID_client = cu.ID_client
WHERE t.date_new >= '2015-06-01' AND t.date_new <  '2016-06-01'
GROUP BY ms.month, cu.gender
ORDER BY ms.month, FIELD(cu.gender, 'M','F','NA');


/*-------------------------3-----------------------------*/
SELECT
  CASE 
    WHEN cu.Age IS NULL THEN 'NA'
    ELSE CONCAT(FLOOR(cu.Age/10)*10, '-', FLOOR(cu.Age/10)*10 + 9)
  END AS age_group,
  COUNT(*)                AS ops_count,
  SUM(t.Sum_payment)      AS total_sum
FROM transactions t
LEFT JOIN customers cu
  ON t.ID_client = cu.ID_client
WHERE t.date_new BETWEEN '2015-06-01' AND '2016-05-31'
GROUP BY age_group
ORDER BY
  age_group = 'NA',
  age_group;


SELECT DATE_FORMAT(t.date_new, '%Y-Q%q') AS quarter,
  CASE 
    WHEN cu.Age IS NULL THEN 'NA'
    ELSE CONCAT(FLOOR(cu.Age/10)*10, '-', FLOOR(cu.Age/10)*10 + 9)
  END AS age_group, COUNT(*) AS ops_count, SUM(t.Sum_payment) AS total_sum,
  ROUND( COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (PARTITION BY DATE_FORMAT(t.date_new, '%Y-Q%q')),2) AS pct_ops,
  ROUND(SUM(t.Sum_payment) * 100.0 /SUM(SUM(t.Sum_payment)) OVER (PARTITION BY DATE_FORMAT(t.date_new, '%Y-Q%q')),2) AS pct_sum  
FROM transactions t
LEFT JOIN customers cu ON t.ID_client = cu.ID_client
WHERE t.date_new BETWEEN '2015-06-01' AND '2016-05-31'
GROUP BY quarter, age_group
ORDER BY quarter, age_group = 'NA', age_group;

