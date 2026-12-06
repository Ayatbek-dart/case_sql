-- UPDATE 1
SELECT agent_id, commission_rate FROM agents
WHERE agent_id IN (SELECT agent_id FROM deals WHERE status = 'completed'
                   GROUP BY agent_id HAVING COUNT(*) >= 15)
ORDER BY agent_id;

UPDATE agents
SET commission_rate = LEAST(commission_rate + 0.005, 0.100)
WHERE agent_id IN (SELECT agent_id FROM deals WHERE status = 'completed'
                   GROUP BY agent_id HAVING COUNT(*) >= 15);

SELECT agent_id, commission_rate FROM agents
WHERE agent_id IN (SELECT agent_id FROM deals WHERE status = 'completed'
                   GROUP BY agent_id HAVING COUNT(*) >= 15)
ORDER BY agent_id;

-- UPDATE 2
SELECT COUNT(*) AS to_expire FROM listings WHERE status = 'active' AND listed_date < '2025-09-01';

UPDATE listings
SET status = 'expired', closed_date = DATE '2026-11-23'
WHERE status = 'active' AND listed_date < '2025-09-01';

SELECT status, COUNT(*) FROM listings GROUP BY status ORDER BY status;

-- DELETE
SELECT COUNT(*) AS to_delete FROM viewing_appointments
WHERE status = 'cancelled' AND scheduled_at < '2025-01-01';

DELETE FROM viewing_appointments
WHERE status = 'cancelled' AND scheduled_at < '2025-01-01';

SELECT COUNT(*) AS viewings_left FROM viewing_appointments;

-- ALTER TABLE 1
ALTER TABLE agents ADD COLUMN avg_rating NUMERIC(3,2);

UPDATE agents a
SET avg_rating = (SELECT ROUND(AVG(r.rating), 2) FROM reviews r WHERE r.agent_id = a.agent_id);

SELECT agent_id, last_name, avg_rating FROM agents
WHERE avg_rating IS NOT NULL ORDER BY avg_rating DESC LIMIT 5;

-- ALTER TABLE 2
ALTER TABLE listings
    ADD CONSTRAINT chk_listings_price_min CHECK (price >= 30000);

-- DROP TABLE
CREATE TABLE listings_archive AS
SELECT * FROM listings WHERE status = 'expired';

SELECT COUNT(*) AS archived_rows FROM listings_archive;

DROP TABLE listings_archive;
