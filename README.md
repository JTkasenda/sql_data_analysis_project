# Data Analyst Job Market Analysis with SQL

## Introduction

This project uses SQL to explore the 2023 data analyst job market, with a focus on remote roles. It looks at which jobs pay the most, which skills employers ask for, and which skills combine high demand with high salaries.

The queries are in the [project_sql](project_sql/) folder.

## Background

I built this project to work out which skills are most worth learning for a data analyst, using real job postings instead of guesswork.

The dataset comes from a SQL course and covers job postings from 2023:

| Table | Contents | Rows |
|---|---|---|
| `job_postings_fact` | Job postings: title, location, salary, date | 787,686 |
| `company_dim` | Companies | 140,033 |
| `skills_dim` | Skills and their type | 259 |
| `skills_job_dim` | Links between jobs and skills | 3,669,604 |

Of these postings, 196,593 are for data analysts and 13,331 of those are remote. Only 604 of the remote postings include a yearly salary, so the remote salary findings rest on that smaller group.

### Questions

1. What are the top-paying remote data analyst jobs?
2. What skills do those jobs require?
3. What skills are most in demand for remote data analysts?
4. Which skills are associated with the highest salaries?
5. What are the optimal skills to learn, combining demand and salary?

## Tools I Used

- **SQL:** the language used for all of the analysis.
- **PostgreSQL:** the database that stores the job postings.
- **Visual Studio Code with SQLTools:** for connecting to the database and writing and running queries.
- **Git and GitHub:** for version control and sharing the project.

## The Analysis

### 1. Top-paying remote data analyst jobs

I filtered for remote data analyst postings with a yearly salary and sorted them from highest to lowest.

```sql
SELECT
    job_id,
    job_title,
    job_location,
    job_schedule_type,
    cd.name AS company_name,
    salary_year_avg,
    job_posted_date
FROM job_postings_fact jpf
LEFT JOIN company_dim cd ON
    jpf.company_id = cd.company_id
WHERE
    job_title_short = 'Data Analyst' AND
    job_work_from_home = TRUE AND
    salary_year_avg IS NOT NULL
ORDER BY salary_year_avg DESC
LIMIT 10;
```

![Bar chart of the ten top-paying remote data analyst jobs](images/1_top_paying_jobs.svg)

<details>
<summary>View the data</summary>

| Job title | Company | Average yearly salary |
|---|---|---:|
| Data Analyst | Mantys | $650,000 |
| Director of Analytics | Meta | $336,500 |
| Associate Director- Data Insights | AT&T | $255,830 |
| Data Analyst, Marketing | Pinterest | $232,423 |
| Data Analyst (Hybrid/Remote) | UCLA Health | $217,000 |
| Principal Data Analyst (Remote) | SmartAsset | $205,000 |
| Director, Data Analyst - HYBRID | Inclusively | $189,309 |
| Principal Data Analyst, AV Performance Analysis | Motional | $189,000 |
| Principal Data Analyst | SmartAsset | $186,000 |
| ERM Data Analyst | Get It Recruit | $184,000 |

</details>

- **Wide range:** the top 10 run from $184,000 to $650,000. The Mantys posting is an outlier, at nearly twice the next salary.
- **Seniority matters:** six of the ten titles are director, associate director or principal roles.

### 2. Skills required by the top-paying jobs

I put the first query in a CTE and joined it to the skills tables. Eight of the ten jobs have skills listed; Mantys and Meta do not.

Full query: [2_top_paying_job_skills.sql](project_sql/2_top_paying_job_skills.sql)

![Bar chart of skills required by the top-paying jobs](images/2_top_paying_job_skills.svg)

<details>
<summary>View the data</summary>

| Skill | Jobs (out of 8) |
|---|---:|
| SQL | 8 |
| Python | 7 |
| Tableau | 6 |
| R | 4 |
| Excel, Pandas, Snowflake | 3 each |

</details>

- **SQL and Python go together:** every job asks for SQL, and seven of the eight also ask for Python.
- **Tableau leads Power BI, 6 to 2:** both jobs that mention Power BI also list Tableau.

### 3. Most in-demand skills for remote data analysts

I counted how often each skill appears in remote data analyst postings, with or without a salary.

```sql
SELECT
    skills,
    COUNT(jpf.job_id) AS demand_count
FROM job_postings_fact jpf
INNER JOIN skills_job_dim AS sjd
ON jpf.job_id = sjd.job_id
INNER JOIN skills_dim AS sd
ON sd.skill_id = sjd.skill_id
WHERE jpf.job_title_short = 'Data Analyst' AND job_work_from_home = TRUE
GROUP BY skills
ORDER BY demand_count DESC
LIMIT 5;
```

![Bar chart of the five most in-demand skills](images/3_in_demand_skills.svg)

<details>
<summary>View the data</summary>

| Skill | Postings |
|---|---:|
| SQL | 7,291 |
| Excel | 4,611 |
| Python | 4,330 |
| Tableau | 3,745 |
| Power BI | 2,609 |

</details>

- **SQL is the clear leader:** it appears in about 55% of remote data analyst postings.
- **The basics still count:** Excel ranks second, ahead of Python and the visualization tools.

### 4. Skills associated with the highest salaries

I averaged the salary for each skill. Unlike the other queries, this one covers all data analyst postings with a salary, not only remote ones.

Full query: [4_top_paying_skills](project_sql/4_top_paying_skills)

![Bar chart of the ten skills with the highest average salary](images/4_top_paying_skills.svg)

<details>
<summary>View the data</summary>

| Skill | Average salary | Postings with a salary |
|---|---:|---:|
| SVN | $400,000 | 1 |
| Solidity | $179,000 | 1 |
| Couchbase | $160,515 | 1 |
| DataRobot | $155,486 | 1 |
| Golang | $155,000 | 2 |
| MXNet | $149,000 | 2 |
| dplyr | $147,633 | 3 |
| VMware | $147,500 | 1 |
| Terraform | $146,734 | 3 |
| Twilio | $138,500 | 2 |

</details>

- **Small samples dominate:** none of these skills appears in more than three postings with a salary, so the averages say little about typical pay. I added the posting counts to show this.
- **Better-supported examples:** Kafka averages $129,999 across 40 postings and PyTorch $125,226 across 20, which suggests that engineering and machine learning skills can pay well.

### 5. Optimal skills to learn

I used two CTEs to combine demand and average salary for remote postings with a salary, keeping only skills that appear in more than 10 postings.

Full query: [5_.optimal_skill.sql](project_sql/5_.optimal_skill.sql)

![Scatter chart of skill demand against average salary](images/5_optimal_skills.svg)

<details>
<summary>View the data</summary>

**Highest-paying skills**

| Skill | Postings | Average salary |
|---|---:|---:|
| Go | 27 | $115,320 |
| Confluence | 11 | $114,210 |
| Hadoop | 22 | $113,193 |
| Snowflake | 37 | $112,948 |
| Azure | 34 | $111,225 |
| BigQuery | 13 | $109,654 |
| AWS | 32 | $108,317 |

**Skills with more than 100 postings**

| Skill | Postings | Average salary |
|---|---:|---:|
| SQL | 398 | $97,237 |
| Excel | 256 | $87,288 |
| Python | 236 | $101,397 |
| Tableau | 230 | $99,288 |
| R | 148 | $100,499 |
| Power BI | 110 | $97,431 |

</details>

- **Best balance:** Python, R and Tableau combine strong demand with average salaries of about $100,000.
- **Cloud skills pay more:** Snowflake, Azure, BigQuery and AWS average between $108,000 and $113,000, but appear in far fewer postings.

## What I Learned

- **Joining tables:** I connected job postings, companies and skills through a linking table, and learned when to use `LEFT JOIN` or `INNER JOIN`.
- **Structuring queries with CTEs:** I used `WITH` clauses to break a complex question into smaller, readable steps.
- **Aggregating data:** I used `COUNT`, `AVG`, `ROUND` and `GROUP BY` to turn thousands of postings into clear summaries.
- **Questioning averages:** a high average can come from a single posting, so checking the sample size matters.
- **Turning questions into queries:** I practiced going from a real-world question to a query, and from its result to an insight.

## Conclusions

1. **The highest salaries are exceptional.** Remote data analyst jobs reach $650,000, but the average among the 604 with a salary is about $94,800.
2. **SQL is the most important skill.** It is the most requested skill overall and appears in all eight top-paying jobs with listed skills.
3. **Python and Tableau are strong next steps.** Both are in high demand and are common in the top-paying jobs.
4. **Cloud skills can set a candidate apart.** Snowflake, Azure and AWS are linked to higher average salaries.
5. **Niche skills need caution.** Their high averages often come from only a few postings.

These results show associations, not proof that learning a skill raises pay. Seniority, location and company also affect salaries, and most postings do not list one.

For someone starting out, the data suggests learning SQL first, then Python and Tableau, and adding a cloud platform later.
