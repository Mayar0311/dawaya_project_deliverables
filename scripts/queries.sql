-- Question 1:List every product whose current unit price 
-- is above EGP 300, with its category, sorted from the most expensive.
SELECT 
    p.product_id,
    p.product_name,
    c.category_name,
    p.unit_price
FROM products p
JOIN categories c ON p.category_id = c.category_id
WHERE p.unit_price > 300
ORDER BY p.unit_price DESC;

-- Question 2:List all transactions at Dawaya Heliopolis in August 2026 
-- with their date, pharmacist and payment method, newest first.
SELECT 
    s.transaction_id,
    s.transaction_date,
    p.pharmacist_name,
    s.payment_method
FROM sales s
JOIN branches b ON s.branch_id = b.id
JOIN pharmacists p ON s.pharmacist_id = p.pharmacist_id
WHERE b.branch_name = 'Dawaya Heliopolis'
  AND s.transaction_date >= '2026-08-01 00:00:00'
  AND s.transaction_date < '2026-09-01 00:00:00'
ORDER BY s.transaction_date DESC;

-- Question 3: List the guest checkouts (no loyalty customer) that were 
-- paid in cash at Dawaya Nasr City or Dawaya Dokki, sorted by date.
SELECT 
    s.transaction_id,
    s.transaction_date,
    b.branch_name,
    s.payment_method,
    s.customer_id
FROM sales s
JOIN branches b ON s.branch_id = b.id
WHERE s.customer_id IS NULL
  AND s.payment_method = 'Cash'
  AND (b.branch_name = 'Dawaya Nasr City' OR b.branch_name = 'Dawaya Dokki')
ORDER BY s.transaction_date ASC;

-- Question 4: For each branch, show the total revenue and the number of transactions. 
-- Show only branches with more than 35 transactions, highest revenue first.
SELECT 
    b.branch_name,
    COUNT(DISTINCT s.transaction_id) AS number_of_transactions,
    SUM(si.quantity * si.price_at_sale) AS revenue
FROM sales s
JOIN branches b ON s.branch_id = b.id
JOIN sale_items si ON s.transaction_id = si.transaction_id
GROUP BY b.branch_name
HAVING COUNT(DISTINCT s.transaction_id) > 35
ORDER BY revenue DESC;

-- Question 5: For each product category, show the total quantity sold and 
-- the average unit price. Show only categories with more than 90 units sold.
SELECT 
    c.category_name,
    SUM(s.quantity) AS total_quantity,
    ROUND(AVG(p.unit_price), 2) AS average_price
FROM sale_items s
JOIN products p ON s.product_id = p.product_id
JOIN categories c ON p.category_id = c.category_id
GROUP BY c.category_name
HAVING SUM(s.quantity) > 90;

-- Question 6: For each pharmacist, show the total revenue they handled and 
-- their average transaction value. Show only pharmacists above EGP 15,000.
SELECT 
    p.pharmacist_name,
    SUM(si.quantity * si.price_at_sale) AS revenue,
    ROUND(SUM(si.quantity * si.price_at_sale) / COUNT(DISTINCT s.transaction_id), 2) AS average_transaction_value
FROM sale_items si
JOIN sales s ON s.transaction_id = si.transaction_id
JOIN pharmacists p ON p.pharmacist_id = s.pharmacist_id
GROUP BY p.pharmacist_name
HAVING SUM(si.quantity * si.price_at_sale) > 15000;

-- Question 7: Who are the top 10 loyalty customers by total spend? 
-- Show name, phone, number of visits and total spent.
SELECT 
    c.customer_name,
    c.customer_phone,
    COUNT(DISTINCT s.transaction_id) AS number_of_visits,
    SUM(si.quantity * si.price_at_sale) AS total_spent
FROM customers c
INNER JOIN sales s ON c.customer_id = s.customer_id
INNER JOIN sale_items si ON s.transaction_id = si.transaction_id
GROUP BY c.customer_id, c.customer_name, c.customer_phone
ORDER BY total_spent DESC
LIMIT 10;

-- Question 8: Print an itemized receipt for transaction `TXN-7009`: date, 
-- branch, pharmacist, customer, each product with quantity, unit price and 
-- line total.
SELECT 
    s.transaction_date,
    b.branch_name,
    p.pharmacist_name,
    COALESCE(c.customer_name, 'Guest') AS customer_name,
    pr.product_name,
    si.quantity,
    si.price_at_sale AS unit_price,
    (si.quantity * si.price_at_sale) AS line_total
FROM sales s
INNER JOIN branches b ON s.branch_id = b.id
INNER JOIN pharmacists p ON s.pharmacist_id = p.pharmacist_id
LEFT JOIN customers c ON s.customer_id = c.customer_id
INNER JOIN sale_items si ON s.transaction_id = si.transaction_id
INNER JOIN products pr ON si.product_id = pr.product_id
WHERE s.transaction_id = 26

-- Question 9: For Dawaya Smouha, list every product sold with its category 
-- and total quantity, sorted by category and then by quantity (highest first).
SELECT 
    p.product_name,
    c.category_name,
    SUM(si.quantity) AS total_quantity
FROM sales s
INNER JOIN branches b ON s.branch_id = b.id
INNER JOIN sale_items si ON s.transaction_id = si.transaction_id
INNER JOIN products p ON si.product_id = p.product_id
INNER JOIN categories c ON p.category_id = c.category_id
WHERE b.branch_name = 'Dawaya Smouha'
GROUP BY p.product_name, c.category_name
ORDER BY  c.category_name, total_quantity DESC;

-- Question 10: List every branch with each of its pharmacists and the revenue 
-- each pharmacist handled. Branches and pharmacists with no sales (such as the 
-- new Dawaya New Capital branch in `data_dictionary.md`) must still appear, 
-- with 0 revenue.
SELECT 
    b.branch_name,
    p.pharmacist_name,
    COALESCE(SUM(si.quantity * si.price_at_sale), 0) AS revenue
FROM branches b
LEFT JOIN pharmacists p ON b.id = p.branch_id
LEFT JOIN sales s ON p.pharmacist_id = s.pharmacist_id
LEFT JOIN sale_items si ON s.transaction_id = si.transaction_id
GROUP BY b.branch_name, p.pharmacist_name
ORDER BY b.branch_name, revenue DESC;