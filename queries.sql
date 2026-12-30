-- Motor insurance pricing: SQL summaries
-- These run in SQLite inside the notebook 01_explore.ipynb,
-- which creates the four tables used below:
--   policies     one row per policy
--   claims       one row per claim, capped at EUR 100,000
--   full_claims  one row per claim, original amounts
--   drivers      one row per policy, with driver details


-- 1. How often do people claim in each area?
SELECT
  Area,
  SUM(ClaimNb) AS Claims,
  SUM(Exposure) AS Years,
  SUM(ClaimNb) / SUM(Exposure)
    AS Frequency
FROM policies
GROUP BY Area
ORDER BY Area;


-- 2. How much does an average claim cost in each area?
-- JOIN leaves out the 195 claims with no matching policy.
SELECT
  policies.Area,
  COUNT(*) AS Claims,
  AVG(claims.CappedAmount)
    AS AverageClaim
FROM claims
JOIN policies
  ON claims.IDpol = policies.IDpol
GROUP BY policies.Area
ORDER BY policies.Area;


-- 3. Who made the 10 biggest claims?
-- LEFT JOIN keeps every claim, even with no matching policy.
SELECT
  full_claims.ClaimAmount,
  drivers.DrivAge,
  drivers.BonusMalus,
  drivers.Area
FROM full_claims
LEFT JOIN drivers
  ON full_claims.IDpol
   = drivers.IDpol
ORDER BY
  full_claims.ClaimAmount DESC
LIMIT 10;
