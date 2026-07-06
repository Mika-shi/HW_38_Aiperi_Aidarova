USE study_database;

SELECT
    result_year AS `Год`,
    result_month AS `Месяц`,
    result_day AS `День`,
    total_sum AS `Сумма`
FROM (
    SELECT
        y AS sort_year,
        0 AS sort_month,
        0 AS sort_day,
        1 AS sort_level,
        y AS result_year,
        NULL AS result_month,
        NULL AS result_day,
        total_sum
    FROM (
        SELECT
            YEAR(action_date) AS y,
            SUM(qty * price) AS total_sum
        FROM actions
        GROUP BY YEAR(action_date)
    ) AS year_totals

    UNION ALL

    SELECT
        y AS sort_year,
        m AS sort_month,
        0 AS sort_day,
        2 AS sort_level,
        NULL AS result_year,
        CASE m
            WHEN 1 THEN 'январь'
            WHEN 2 THEN 'февраль'
            WHEN 3 THEN 'март'
            WHEN 4 THEN 'апрель'
            WHEN 5 THEN 'май'
            WHEN 6 THEN 'июнь'
            WHEN 7 THEN 'июль'
            WHEN 8 THEN 'август'
            WHEN 9 THEN 'сентябрь'
            WHEN 10 THEN 'октябрь'
            WHEN 11 THEN 'ноябрь'
            WHEN 12 THEN 'декабрь'
        END AS result_month,
        NULL AS result_day,
        total_sum
    FROM (
        SELECT
            YEAR(action_date) AS y,
            MONTH(action_date) AS m,
            SUM(qty * price) AS total_sum
        FROM actions
        GROUP BY YEAR(action_date), MONTH(action_date)
    ) AS month_totals

    UNION ALL

    SELECT
        y AS sort_year,
        m AS sort_month,
        d AS sort_day,
        3 AS sort_level,
        NULL AS result_year,
        NULL AS result_month,
        DATE_FORMAT(full_date, '%d.%m.%Y') AS result_day,
        total_sum
    FROM (
        SELECT
            YEAR(action_date) AS y,
            MONTH(action_date) AS m,
            DAY(action_date) AS d,
            DATE(action_date) AS full_date,
            SUM(qty * price) AS total_sum
        FROM actions
        GROUP BY YEAR(action_date), MONTH(action_date), DAY(action_date), DATE(action_date)
    ) AS day_totals
) AS totals
ORDER BY sort_year, sort_month, sort_level, sort_day;