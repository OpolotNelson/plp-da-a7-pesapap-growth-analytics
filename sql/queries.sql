
-- Data validation: Count valid and invalid transactions.
SELECT
    COUNT(*) AS total_transactions,
    SUM(CASE WHEN DATE(t.txn_date) < DATE(u.signup_date)
        THEN 1 ELSE 0 END) AS invalid_transactions,
    SUM(CASE WHEN DATE(t.txn_date) >= DATE(u.signup_date)
        THEN 1 ELSE 0 END) AS valid_transactions
FROM transactions t
JOIN users u ON t.user_id = u.user_id;

-- Question a: How many users registered in each county?
SELECT
    county,
    COUNT(*) AS registered_users
FROM users
GROUP BY county
ORDER BY registered_users DESC;

-- Question b: Which acquisition channels brought the most users?
SELECT
    acquisition_channel,
    COUNT(*) AS registered_users
FROM users
GROUP BY acquisition_channel
ORDER BY registered_users DESC;

-- Question c: What is the total transaction value by product?
SELECT
    t.product,
    SUM(t.amount) AS total_transaction_value
FROM transactions t
JOIN users u ON t.user_id = u.user_id
WHERE DATE(t.txn_date) >= DATE(u.signup_date)
GROUP BY t.product
ORDER BY total_transaction_value DESC;

-- Question d: What is the average transaction value by county?
SELECT
    u.county,
    AVG(t.amount) AS average_transaction_value
FROM transactions t
JOIN users u ON t.user_id = u.user_id
WHERE DATE(t.txn_date) >= DATE(u.signup_date)
GROUP BY u.county
ORDER BY average_transaction_value DESC;

-- Question e: Which users generated the highest transaction value?
SELECT
    t.user_id,
    COUNT(t.txn_id) AS transaction_count,
    SUM(t.amount) AS total_transaction_value
FROM transactions t
JOIN users u ON t.user_id = u.user_id
WHERE DATE(t.txn_date) >= DATE(u.signup_date)
GROUP BY t.user_id
ORDER BY total_transaction_value DESC
LIMIT 10;

-- Question f: What is the monthly transaction volume and value?
SELECT
    STRFTIME('%Y-%m', t.txn_date) AS transaction_month,
    COUNT(t.txn_id) AS transaction_volume,
    SUM(t.amount) AS transaction_value
FROM transactions t
JOIN users u ON t.user_id = u.user_id
WHERE DATE(t.txn_date) >= DATE(u.signup_date)
GROUP BY STRFTIME('%Y-%m', t.txn_date)
ORDER BY transaction_month;

-- Question g: How does monthly transaction value change compared with the previous month?
WITH monthly_value AS (
    SELECT
        STRFTIME('%Y-%m', t.txn_date) AS transaction_month,
        SUM(t.amount) AS transaction_value
    FROM transactions t
    JOIN users u ON t.user_id = u.user_id
    WHERE DATE(t.txn_date) >= DATE(u.signup_date)
    GROUP BY STRFTIME('%Y-%m', t.txn_date)
),
monthly_comparison AS (
    SELECT
        transaction_month,
        transaction_value,
        LAG(transaction_value) OVER (
            ORDER BY transaction_month
        ) AS previous_month_value
    FROM monthly_value
)
SELECT
    transaction_month,
    transaction_value,
    previous_month_value,
    CASE
        WHEN previous_month_value IS NULL THEN 'First month'
        WHEN transaction_value > previous_month_value THEN 'Increased'
        WHEN transaction_value < previous_month_value THEN 'Decreased'
        ELSE 'Unchanged'
    END AS growth_status
FROM monthly_comparison
ORDER BY transaction_month;

-- Question h: How do monthly active users compare with the previous month?
WITH monthly_active_users AS (
    SELECT
        STRFTIME('%Y-%m', t.txn_date) AS activity_month,
        COUNT(DISTINCT t.user_id) AS active_users
    FROM transactions t
    JOIN users u ON t.user_id = u.user_id
    WHERE DATE(t.txn_date) >= DATE(u.signup_date)
    GROUP BY STRFTIME('%Y-%m', t.txn_date)
),
active_user_comparison AS (
    SELECT
        activity_month,
        active_users,
        LAG(active_users) OVER (
            ORDER BY activity_month
        ) AS previous_month_active_users
    FROM monthly_active_users
)
SELECT
    activity_month,
    active_users,
    previous_month_active_users,
    CASE
        WHEN previous_month_active_users IS NULL THEN 'First month'
        WHEN active_users > previous_month_active_users THEN 'Increased'
        WHEN active_users < previous_month_active_users THEN 'Decreased'
        ELSE 'Unchanged'
    END AS activity_status
FROM active_user_comparison
ORDER BY activity_month;
