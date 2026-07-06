USE study_database;

SELECT
    result_supplier AS `Поставщик`,
    result_year AS `Год`,
    result_category AS `Категория`,
    total_sum AS `Сумма`
FROM (
    SELECT
        supplier AS sort_supplier,
        0 AS sort_year,
        1 AS sort_level,
        '' AS sort_category,
        supplier AS result_supplier,
        NULL AS result_year,
        NULL AS result_category,
        total_sum
    FROM (
        SELECT
            suppliers.supplier,
            SUM(actions.qty * actions.price) AS total_sum
        FROM actions
        INNER JOIN suppliers ON actions.supplier_id = suppliers.id
        GROUP BY suppliers.id, suppliers.supplier
    ) AS supplier_totals

    UNION ALL

    SELECT
        supplier AS sort_supplier,
        y AS sort_year,
        2 AS sort_level,
        '' AS sort_category,
        NULL AS result_supplier,
        y AS result_year,
        NULL AS result_category,
        total_sum
    FROM (
        SELECT
            suppliers.supplier,
            YEAR(actions.action_date) AS y,
            SUM(actions.qty * actions.price) AS total_sum
        FROM actions
        INNER JOIN suppliers ON actions.supplier_id = suppliers.id
        GROUP BY suppliers.id, suppliers.supplier, YEAR(actions.action_date)
    ) AS supplier_year_totals

    UNION ALL

    SELECT
        supplier AS sort_supplier,
        y AS sort_year,
        3 AS sort_level,
        category AS sort_category,
        NULL AS result_supplier,
        NULL AS result_year,
        category AS result_category,
        total_sum
    FROM (
        SELECT
            suppliers.supplier,
            YEAR(actions.action_date) AS y,
            categories.category,
            SUM(actions.qty * actions.price) AS total_sum
        FROM actions
        INNER JOIN suppliers ON actions.supplier_id = suppliers.id
        INNER JOIN products ON actions.product_id = products.id
        INNER JOIN categories ON products.category_id = categories.id
        GROUP BY
            suppliers.id,
            suppliers.supplier,
            YEAR(actions.action_date),
            categories.id,
            categories.category
    ) AS supplier_year_category_totals
) AS totals
ORDER BY sort_supplier, sort_year, sort_level, sort_category;