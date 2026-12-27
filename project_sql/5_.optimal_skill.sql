WITH skills_demand AS (
    SELECT
        sjd.skill_id,
        COUNT(jpf.job_id) AS demand_count
    FROM job_postings_fact jpf
    INNER JOIN skills_job_dim sjd
        ON jpf.job_id = sjd.job_id
    WHERE
        jpf.job_title_short = 'Data Analyst'
        AND jpf.job_work_from_home = TRUE
        AND jpf.salary_year_avg IS NOT NULL
    GROUP BY sjd.skill_id
),

average_salary AS (
    SELECT
        sjd.skill_id,
        ROUND(AVG(jpf.salary_year_avg), 2) AS salary_avg
    FROM job_postings_fact jpf
    INNER JOIN skills_job_dim sjd
        ON jpf.job_id = sjd.job_id
    WHERE
        jpf.job_title_short = 'Data Analyst'
        AND jpf.job_work_from_home = TRUE
        AND jpf.salary_year_avg IS NOT NULL
    GROUP BY sjd.skill_id
)

SELECT
    sd.skill_id,
    sd.skills,
    skd.demand_count,
    avs.salary_avg
FROM skills_demand skd
INNER JOIN average_salary avs
    ON skd.skill_id = avs.skill_id
INNER JOIN skills_dim sd
    ON skd.skill_id = sd.skill_id
WHERE skd.demand_count > 10
ORDER BY avs.salary_avg DESC, skd.demand_count DESC;