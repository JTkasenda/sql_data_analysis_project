
-- SELECT
--     job_post_skills.skills,
--     ROUND(AVG(job_post_skills.salary_year_avg),2) AS avg_salary
-- FROM
-- (
-- WITH job_skills AS (
--     SELECT
--         job_id,
--         job_title,
--         cd.name AS company_name,
--         salary_year_avg,
--         job_posted_date
--     FROM job_postings_fact jpf
--     LEFT JOIN company_dim cd ON
--         jpf.company_id = cd.company_id
--     WHERE 
--         job_title_short = 'Data Analyst' AND 
--         job_work_from_home = TRUE AND
--         salary_year_avg IS NOT NULL
--     ORDER BY salary_year_avg DESC
--     LIMIT 10
-- )
-- SELECT
--     jk.*,
--     sd.skills
-- FROM job_skills AS jk
-- INNER JOIN skills_job_dim AS sjd
-- ON jk.job_id = sjd.job_id
-- INNER JOIN skills_dim  AS sd
-- ON sd.skill_id = sjd.skill_id
-- ORDER BY jk.salary_year_avg DESC
-- ) AS job_post_skills
-- GROUP BY job_post_skills.skills 
-- ORDER BY avg_salary DESC;

-- Sam → SELECT
-- Found → FROM
-- Jack → JOIN ... ON
-- While → WHERE
-- Going → GROUP BY
-- Home → HAVING
-- On → ORDER BY
-- Leave → LIMIT / OFFSET



SELECT 
    skills,
    COUNT(jpf.job_id) AS demand_count
FROM job_postings_fact jpf
INNER JOIN skills_job_dim AS sjd
ON jpf.job_id = sjd.job_id
INNER JOIN skills_dim  AS sd
ON sd.skill_id = sjd.skill_id
WHERE jpf.job_title_short = 'Data Analyst' AND job_work_from_home = TRUE
GROUP BY skills
ORDER BY demand_count DESC
LIMIT 5;