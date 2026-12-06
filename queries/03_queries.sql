-- 0.1
SELECT 'branches' AS table_name, COUNT(*) AS row_count FROM branches
UNION ALL SELECT 'agents', COUNT(*) FROM agents
UNION ALL SELECT 'sellers', COUNT(*) FROM sellers
UNION ALL SELECT 'buyers', COUNT(*) FROM buyers
UNION ALL SELECT 'property_types', COUNT(*) FROM property_types
UNION ALL SELECT 'properties', COUNT(*) FROM properties
UNION ALL SELECT 'property_addresses', COUNT(*) FROM property_addresses
UNION ALL SELECT 'features', COUNT(*) FROM features
UNION ALL SELECT 'property_features', COUNT(*) FROM property_features
UNION ALL SELECT 'listings', COUNT(*) FROM listings
UNION ALL SELECT 'viewing_appointments', COUNT(*) FROM viewing_appointments
UNION ALL SELECT 'deals', COUNT(*) FROM deals
UNION ALL SELECT 'deal_participants', COUNT(*) FROM deal_participants
UNION ALL SELECT 'payments', COUNT(*) FROM payments
UNION ALL SELECT 'commissions', COUNT(*) FROM commissions
UNION ALL SELECT 'reviews', COUNT(*) FROM reviews
ORDER BY row_count DESC;

-- 1.1
SELECT DISTINCT city
FROM property_addresses
ORDER BY city;

-- 1.2
SELECT listing_id, property_id, price, listed_date
FROM listings
WHERE listing_type = 'sale'
  AND status = 'active'
  AND price BETWEEN 30000000 AND 60000000
ORDER BY price DESC
LIMIT 10;

-- 1.3
SELECT property_id, title, area_sqm, rooms, year_built
FROM properties
WHERE type_id IN (1, 2)
  AND rooms >= 2
  AND area_sqm BETWEEN 50 AND 90
  AND year_built >= 2015
ORDER BY area_sqm
LIMIT 15;

-- 1.4
SELECT agent_id, first_name, last_name, hire_date, commission_rate, status
FROM agents
WHERE NOT status = 'resigned'
  AND (commission_rate >= 0.030 OR hire_date < '2020-01-01')
ORDER BY hire_date;

-- 1.5
SELECT seller_id, full_name, seller_type, email
FROM sellers
WHERE full_name LIKE 'ТОО%'
ORDER BY full_name
LIMIT 10;

-- 1.6
SELECT buyer_id, full_name, email, budget_min, budget_max
FROM buyers
WHERE email LIKE '%@gmail.com'
  AND buyer_type = 'investor'
ORDER BY registered_at;

-- 1.7
SELECT appointment_id, listing_id, buyer_id, scheduled_at, status
FROM viewing_appointments
WHERE status IN ('cancelled', 'no_show')
  AND scheduled_at >= '2026-01-01'
ORDER BY scheduled_at DESC
LIMIT 10;

-- 1.8
SELECT payment_id, deal_id, amount, payment_date
FROM payments
WHERE payment_method = 'mortgage'
  AND amount > 50000000
ORDER BY amount DESC
LIMIT 10;

-- 2.1
SELECT COUNT(*) AS active_listings,
       COUNT(DISTINCT agent_id) AS agents_with_active_listings
FROM listings
WHERE status = 'active';

-- 2.2
SELECT SUM(deal_price) AS total_sales_volume
FROM deals
WHERE deal_type = 'sale' AND status = 'completed';

-- 2.3
SELECT ROUND(AVG(deal_price), 2) AS avg_sale_price
FROM deals
WHERE deal_type = 'sale' AND status = 'completed';

-- 2.4
SELECT MIN(deal_price) AS cheapest_deal,
       MAX(deal_price) AS most_expensive_deal
FROM deals
WHERE deal_type = 'sale' AND status = 'completed';

-- 2.5
SELECT ROUND(AVG(rating), 2) AS avg_rating,
       COUNT(*) AS reviews_count
FROM reviews;

-- 3.1
SELECT listing_type, status, COUNT(*) AS listing_count
FROM listings
GROUP BY listing_type, status
ORDER BY listing_type, listing_count DESC;

-- 3.2
SELECT city, COUNT(*) AS property_count
FROM property_addresses
GROUP BY city
ORDER BY property_count DESC;

-- 3.3
SELECT deal_type, status, COUNT(*) AS deal_count, SUM(deal_price) AS total_amount
FROM deals
GROUP BY deal_type, status
ORDER BY deal_type, status;

-- 3.4
SELECT payment_method, COUNT(*) AS payments_count, SUM(amount) AS total_amount
FROM payments
WHERE status = 'completed'
GROUP BY payment_method
ORDER BY total_amount DESC;

-- 3.5
SELECT EXTRACT(HOUR FROM scheduled_at)::int AS hour_of_day, COUNT(*) AS viewings
FROM viewing_appointments
GROUP BY EXTRACT(HOUR FROM scheduled_at)
ORDER BY hour_of_day;

-- 3.6
SELECT agent_id, COUNT(*) AS completed_deals, SUM(deal_price) AS total_volume
FROM deals
WHERE status = 'completed'
GROUP BY agent_id
HAVING COUNT(*) >= 10
ORDER BY completed_deals DESC;

-- 3.7
SELECT buyer_id, COUNT(*) AS completed_viewings
FROM viewing_appointments
WHERE status = 'completed'
GROUP BY buyer_id
HAVING COUNT(*) >= 4
ORDER BY completed_viewings DESC, buyer_id
LIMIT 15;

-- 3.8
SELECT TO_CHAR(deal_date, 'YYYY-MM') AS month, COUNT(*) AS deals, SUM(deal_price) AS volume
FROM deals
WHERE deal_type = 'sale' AND status = 'completed'
GROUP BY TO_CHAR(deal_date, 'YYYY-MM')
HAVING SUM(deal_price) > 1000000000
ORDER BY month;

-- 3.9
SELECT agent_id, COUNT(*) AS reviews, ROUND(AVG(rating), 2) AS avg_rating
FROM reviews
WHERE review_date >= '2024-01-01'
GROUP BY agent_id
HAVING COUNT(*) >= 3 AND AVG(rating) >= 4.0
ORDER BY avg_rating DESC;

-- 3.10
SELECT seller_id, COUNT(*) AS properties_count, ROUND(AVG(area_sqm), 1) AS avg_area
FROM properties
WHERE status <> 'draft'
GROUP BY seller_id
HAVING COUNT(*) >= 4
ORDER BY properties_count DESC;

-- 4.1
SELECT a.agent_id, a.first_name, a.last_name, b.branch_name, b.city
FROM agents a
INNER JOIN branches b ON b.branch_id = a.branch_id
ORDER BY b.city, a.last_name
LIMIT 15;

-- 4.2
SELECT d.deal_id, d.contract_number, d.deal_date, d.deal_price,
       b.full_name AS buyer, a.first_name || ' ' || a.last_name AS agent
FROM deals d
INNER JOIN buyers b ON b.buyer_id = d.buyer_id
INNER JOIN agents a ON a.agent_id = d.agent_id
WHERE d.status = 'completed'
ORDER BY d.deal_date DESC
LIMIT 10;

-- 4.3
SELECT l.listing_id, t.type_name, pa.city, pa.district, p.area_sqm, l.price,
       ROUND(l.price / p.area_sqm) AS price_per_sqm
FROM listings l
INNER JOIN properties p ON p.property_id = l.property_id
INNER JOIN property_addresses pa ON pa.property_id = p.property_id
INNER JOIN property_types t ON t.type_id = p.type_id
WHERE l.status = 'active' AND l.listing_type = 'sale'
ORDER BY price_per_sqm DESC
LIMIT 10;

-- 4.4
SELECT a.agent_id, a.first_name, a.last_name, a.hire_date
FROM agents a
LEFT JOIN listings l ON l.agent_id = a.agent_id
WHERE l.listing_id IS NULL
ORDER BY a.hire_date;

-- 4.5
SELECT b.buyer_type, COUNT(*) AS buyers_without_deals
FROM buyers b
LEFT JOIN deals d ON d.buyer_id = b.buyer_id
WHERE d.deal_id IS NULL
GROUP BY b.buyer_type
ORDER BY buyers_without_deals DESC;

-- 4.6
SELECT p.property_id, p.title, p.status, p.created_at
FROM properties p
LEFT JOIN listings l ON l.property_id = p.property_id
WHERE l.listing_id IS NULL
ORDER BY p.created_at DESC
LIMIT 10;

-- 4.7
SELECT a.agent_id, a.last_name, COUNT(d.deal_id) AS deals_count
FROM deals d
RIGHT JOIN agents a ON a.agent_id = d.agent_id
GROUP BY a.agent_id, a.last_name
ORDER BY deals_count ASC, a.agent_id
LIMIT 10;

-- 4.8
SELECT *
FROM (
    SELECT p.property_id, l.listing_id
    FROM properties p LEFT JOIN listings l ON l.property_id = p.property_id
    UNION
    SELECT p.property_id, l.listing_id
    FROM properties p RIGHT JOIN listings l ON l.property_id = p.property_id
) AS full_join
WHERE property_id IS NULL OR listing_id IS NULL
ORDER BY property_id;

-- 4.9
SELECT p.property_id, l.listing_id
FROM properties p
FULL OUTER JOIN listings l ON l.property_id = p.property_id
WHERE p.property_id IS NULL OR l.listing_id IS NULL
ORDER BY p.property_id;

-- 4.10
SELECT b.branch_name, COUNT(DISTINCT d.deal_id) AS deals_count,
       SUM(d.deal_price) AS total_volume,
       SUM(c.commission_amount) AS total_commission
FROM branches b
INNER JOIN agents a ON a.branch_id = b.branch_id
INNER JOIN deals d ON d.agent_id = a.agent_id AND d.status = 'completed'
INNER JOIN commissions c ON c.deal_id = d.deal_id
GROUP BY b.branch_name
ORDER BY total_commission DESC;

-- 5.1
SELECT CASE
           WHEN price < 20000000 THEN '1. Эконом (< 20 млн)'
           WHEN price < 50000000 THEN '2. Орташа (20–50 млн)'
           WHEN price < 100000000 THEN '3. Комфорт (50–100 млн)'
           ELSE '4. Премиум (100 млн+)'
       END AS price_segment,
       COUNT(*) AS listings_count
FROM listings
WHERE listing_type = 'sale'
GROUP BY 1
ORDER BY 1;

-- 5.2
SELECT l.listing_id, pa.city, l.price,
       DATE '2026-11-23' - l.listed_date AS days_on_market,
       CASE
           WHEN DATE '2026-11-23' - l.listed_date > 365 THEN 'Өте ұзақ тұр (1 жылдан көп)'
           WHEN DATE '2026-11-23' - l.listed_date > 180 THEN 'Ұзақ тұр (6–12 ай)'
           WHEN DATE '2026-11-23' - l.listed_date > 60 THEN 'Қалыпты (2–6 ай)'
           ELSE 'Жаңа жарнама'
       END AS market_status
FROM listings l
INNER JOIN property_addresses pa ON pa.property_id = l.property_id
WHERE l.status = 'active'
ORDER BY days_on_market DESC
LIMIT 15;

-- 5.3
SELECT a.agent_id, a.last_name,
       SUM(c.commission_amount) AS total_commission,
       CASE
           WHEN SUM(c.commission_amount) >= 30000000 THEN 'Алтын бонус'
           WHEN SUM(c.commission_amount) >= 15000000 THEN 'Күміс бонус'
           WHEN SUM(c.commission_amount) >= 5000000 THEN 'Қола бонус'
           ELSE 'Бонус жоқ'
       END AS bonus_level
FROM agents a
INNER JOIN commissions c ON c.agent_id = a.agent_id
GROUP BY a.agent_id, a.last_name
ORDER BY total_commission DESC
LIMIT 15;

-- 5.4
SELECT CASE
           WHEN rating >= 5 THEN 'Өте жақсы'
           WHEN rating = 4 THEN 'Жақсы'
           WHEN rating = 3 THEN 'Қанағаттанарлық'
           ELSE 'Нашар'
       END AS review_category,
       COUNT(*) AS reviews_count
FROM reviews
GROUP BY 1
ORDER BY reviews_count DESC;

-- 5.5
SELECT deal_id, contract_number, deal_price,
       CASE status
           WHEN 'completed' THEN 'Аяқталды'
           WHEN 'pending' THEN 'Күтілуде'
           WHEN 'cancelled' THEN 'Бас тартылды'
       END AS status_kz
FROM deals
ORDER BY deal_id DESC
LIMIT 10;

-- 6.1
SELECT pa.city,
       COUNT(*) AS deals_count,
       ROUND(AVG(d.deal_price / p.area_sqm)) AS avg_price_per_sqm
FROM deals d
INNER JOIN listings l ON l.listing_id = d.listing_id
INNER JOIN properties p ON p.property_id = l.property_id
INNER JOIN property_addresses pa ON pa.property_id = p.property_id
INNER JOIN property_types t ON t.type_id = p.type_id
WHERE d.deal_type = 'sale' AND d.status = 'completed' AND t.category = 'residential'
GROUP BY pa.city
ORDER BY avg_price_per_sqm DESC;

-- 6.2
SELECT a.agent_id, a.first_name || ' ' || a.last_name AS agent, b.city,
       COUNT(d.deal_id) AS completed_deals,
       SUM(c.commission_amount) AS total_commission
FROM agents a
INNER JOIN branches b ON b.branch_id = a.branch_id
INNER JOIN deals d ON d.agent_id = a.agent_id AND d.status = 'completed'
INNER JOIN commissions c ON c.deal_id = d.deal_id
GROUP BY a.agent_id, a.first_name, a.last_name, b.city
ORDER BY total_commission DESC
LIMIT 10;

-- 6.3
SELECT l.listing_id, t.type_name, pa.city, pa.district, l.listing_type, l.price,
       DATE '2026-11-23' - l.listed_date AS days_on_market,
       a.last_name AS agent
FROM listings l
INNER JOIN properties p ON p.property_id = l.property_id
INNER JOIN property_types t ON t.type_id = p.type_id
INNER JOIN property_addresses pa ON pa.property_id = p.property_id
INNER JOIN agents a ON a.agent_id = l.agent_id
WHERE l.status = 'active'
  AND DATE '2026-11-23' - l.listed_date > 180
ORDER BY days_on_market DESC
LIMIT 15;

-- 6.4
SELECT TO_CHAR(deal_date, 'YYYY-MM') AS month,
       COUNT(*) AS deals,
       SUM(deal_price) FILTER (WHERE deal_type = 'sale') AS sale_volume,
       COUNT(*) FILTER (WHERE deal_type = 'rent') AS rent_deals
FROM deals
WHERE status = 'completed' AND deal_date >= '2026-01-01'
GROUP BY TO_CHAR(deal_date, 'YYYY-MM')
ORDER BY month;

-- 6.5
SELECT d.deal_id, d.contract_number, d.deal_type, d.deal_price,
       COALESCE(SUM(p.amount) FILTER (WHERE p.status = 'completed'), 0) AS paid_amount
FROM deals d
LEFT JOIN payments p ON p.deal_id = d.deal_id
WHERE d.status = 'pending' AND d.deal_type = 'sale'
GROUP BY d.deal_id, d.contract_number, d.deal_type, d.deal_price
HAVING COALESCE(SUM(p.amount) FILTER (WHERE p.status = 'completed'), 0) < d.deal_price
ORDER BY d.deal_price DESC;

-- 6.6
SELECT t.type_name,
       COUNT(*) AS deals_count,
       ROUND(AVG(d.deal_date - l.listed_date)) AS avg_days_to_close
FROM deals d
INNER JOIN listings l ON l.listing_id = d.listing_id
INNER JOIN properties p ON p.property_id = l.property_id
INNER JOIN property_types t ON t.type_id = p.type_id
WHERE d.status = 'completed'
GROUP BY t.type_name
ORDER BY deals_count DESC;
