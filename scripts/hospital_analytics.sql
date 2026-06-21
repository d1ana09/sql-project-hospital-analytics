USE hospital_db;

-- OBJECTIVE 1: ENCOUNTERS OVERVIEW

-- a. How many total encounters occurred each year?

SELECT YEAR(START), COUNT(*) AS total_encounters 
FROM encounters
GROUP BY YEAR(START)
ORDER BY YEAR(START) ASC;





-- OBJECTIVE 1: ENCOUNTERS OVERVIEW

-- b. For each year, what percentage of all encounters belonged to each encounter class
-- (ambulatory, outpatient, wellness, urgent care, emergency, and inpatient)?

SELECT YEAR(START) AS yr,
	ROUND(SUM(CASE WHEN ENCOUNTERCLASS = 'ambulatory' THEN 1 ELSE 0 END) / COUNT(*) *100,1) AS ambulatory,
    ROUND(SUM(CASE WHEN ENCOUNTERCLASS = 'outpatient' THEN 1 ELSE 0 END) / COUNT(*) *100,1) AS outpatient,
    ROUND(SUM(CASE WHEN ENCOUNTERCLASS = 'wellness' THEN 1 ELSE 0 END) / COUNT(*) *100,1) AS wellness,
    ROUND(SUM(CASE WHEN ENCOUNTERCLASS = 'urgentcare' THEN 1 ELSE 0 END) / COUNT(*) *100,1) AS urgent_care,
    ROUND(SUM(CASE WHEN ENCOUNTERCLASS = 'emergency' THEN 1 ELSE 0 END) / COUNT(*) *100,1) AS emergency,
	ROUND(SUM(CASE WHEN ENCOUNTERCLASS = 'inpatient' THEN 1 ELSE 0 END) / COUNT(*) *100,1) AS inpatient,
    COUNT(*) AS total_enct
FROM encounters
GROUP BY yr
ORDER BY yr;








-- OBJECTIVE 1: ENCOUNTERS OVERVIEW
-- c. What percentage of encounters were over 24 hours versus under 24 hours?

SELECT
	ROUND(SUM(CASE WHEN TIMESTAMPDIFF(HOUR, START, STOP) >= 24 THEN 1 ELSE 0 END) / COUNT(*) * 100, 1) AS over_24_hours,
    ROUND(SUM(CASE WHEN TIMESTAMPDIFF(HOUR, START, STOP) < 24 THEN 1 ELSE 0 END) / COUNT(*) * 100, 1) AS under_24_hours
FROM encounters;







-- OBJECTIVE 2: COST & COVERAGE INSIGHTS

-- a. How many encounters had zero payer coverage, and what percentage of total encounters does this represent?

SELECT 
	SUM(CASE WHEN PAYER_COVERAGE = 0.00 THEN 1 ELSE 0 END) AS zero_payer_coverage,
    COUNT(*) AS total_encounters,
	ROUND(SUM(CASE WHEN PAYER_COVERAGE = 0.00 THEN 1 ELSE 0 END)/COUNT(*)*100,1) AS pct_zero_payer_coverage
FROM encounters;




-- OBJECTIVE 2: COST & COVERAGE INSIGHTS
-- b. What are the top 10 most frequent procedures performed and the average base cost for each?

WITH CTE1 AS (
	SELECT 
		DESCRIPTION, AVG(BASE_COST) AS avg_base_cost, COUNT(*) AS total_procedures
	FROM procedures
	GROUP BY DESCRIPTION
),
CTE2 AS (
	SELECT 
	   DESCRIPTION, avg_base_cost,
	   ROW_NUMBER() OVER (ORDER BY total_procedures DESC) AS ranking
FROM CTE1
)
SELECT 
	DESCRIPTION, ROUND(avg_base_cost) AS avg_base_cost
FROM CTE2 
WHERE ranking <= 10;




-- OBJECTIVE 2: COST & COVERAGE INSIGHTS
-- c. What are the top 10 procedures with the highest average base cost and the number of times they were performed?

WITH CTE1 AS (
	SELECT 
		DESCRIPTION, AVG(BASE_COST) AS avg_base_cost, COUNT(*) AS total_procedures
	FROM procedures
	GROUP BY DESCRIPTION
),
CTE2 AS (
	SELECT 
	   DESCRIPTION, avg_base_cost, total_procedures,
	   ROW_NUMBER() OVER (ORDER BY avg_base_cost DESC) AS ranking
FROM CTE1
)
SELECT 
	DESCRIPTION, ROUND(avg_base_cost) AS avg_base_cost, total_procedures
FROM CTE2 
WHERE ranking <= 10;




-- OBJECTIVE 2: COST & COVERAGE INSIGHTS
-- d. What is the average total claim cost for encounters, broken down by payer?

SELECT p.NAME, ROUND(AVG(e.TOTAL_CLAIM_COST)) AS avg_total_claim_cost
FROM encounters e LEFT JOIN payers p ON e.PAYER = p.Id
GROUP BY p.NAME
ORDER BY ROUND(AVG(e.TOTAL_CLAIM_COST)) DESC;





-- OBJECTIVE 3: PATIENT BEHAVIOR ANALYSIS

-- a. How many unique patients were admitted each quarter over time?

SELECT COUNT(DISTINCT(PATIENT)) AS num_unique_patients, CONCAT(YEAR(START), '-Q', QUARTER(START)) AS quarter_admission
FROM encounters
GROUP BY CONCAT(YEAR(START), '-Q', QUARTER(START));






-- OBJECTIVE 3: PATIENT BEHAVIOR ANALYSIS
-- b. How many patients were readmitted within 30 days of a previous encounter?

WITH CTE1 AS (
		SELECT PATIENT, START, STOP,
			  LEAD(START) OVER (PARTITION BY PATIENT ORDER BY START) AS next_start_date
			
		FROM encounters)
SELECT COUNT(DISTINCT PATIENT) AS num_patients
FROM CTE1
WHERE DATEDIFF(next_start_date, STOP) < 30;



-- OBJECTIVE 3: PATIENT BEHAVIOR ANALYSIS
-- c. Which patients had the most readmissions?

WITH CTE1 AS (
	SELECT
		PATIENT, START, STOP,
        LEAD(START) OVER (PARTITION BY PATIENT ORDER BY START) AS next_start_date
	FROM encounters)

SELECT PATIENT, COUNT(*) AS num_readmissions
FROM CTE1
WHERE DATEDIFF(next_start_date, STOP) < 30
GROUP BY PATIENT
ORDER BY num_readmissions DESC;



