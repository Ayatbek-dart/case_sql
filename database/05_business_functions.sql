-- 1
INSERT INTO properties (seller_id, type_id, title, area_sqm, rooms, floor_no, total_floors, year_built, status, created_at)
VALUES (35, 1, 'Пәтер — Бостандық, 78 м² (жаңа объект)', 78.0, 3, 7, 12, 2021, 'available', DATE '2026-11-23');

INSERT INTO property_addresses (property_id, city, district, street, building, apartment, latitude, longitude)
SELECT property_id, 'Алматы', 'Бостандық', 'Әл-Фараби даңғылы', '77', '45', 43.218500, 76.927300
FROM properties WHERE title = 'Пәтер — Бостандық, 78 м² (жаңа объект)';

INSERT INTO property_features (property_id, feature_id)
SELECT p.property_id, f.feature_id
FROM properties p, features f
WHERE p.title = 'Пәтер — Бостандық, 78 м² (жаңа объект)'
  AND f.feature_name IN ('Лифт', 'Жер асты паркинг', 'Балкон');

INSERT INTO listings (property_id, agent_id, listing_type, price, listed_date, status)
SELECT property_id, 1, 'sale', 82000000, DATE '2026-11-23', 'active'
FROM properties WHERE title = 'Пәтер — Бостандық, 78 м² (жаңа объект)';

-- 2
INSERT INTO viewing_appointments (listing_id, buyer_id, agent_id, scheduled_at, status, notes)
SELECT l.listing_id, 10, l.agent_id, TIMESTAMP '2026-11-25 15:00', 'scheduled', 'Бірінші қарау'
FROM listings l JOIN properties p ON p.property_id = l.property_id
WHERE p.title = 'Пәтер — Бостандық, 78 м² (жаңа объект)';

UPDATE viewing_appointments SET status = 'completed', notes = 'Клиент сатып алуға келісті'
WHERE notes = 'Бірінші қарау' AND scheduled_at = TIMESTAMP '2026-11-25 15:00';

-- 3
INSERT INTO deals (listing_id, buyer_id, agent_id, deal_type, deal_date, deal_price, status, contract_number)
SELECT l.listing_id, 10, l.agent_id, 'sale', DATE '2026-11-27', 80000000, 'pending', 'RE-2026-DEMO1'
FROM listings l JOIN properties p ON p.property_id = l.property_id
WHERE p.title = 'Пәтер — Бостандық, 78 м² (жаңа объект)';

INSERT INTO deal_participants (deal_id, role, buyer_id, share_percent)
SELECT deal_id, 'buyer', buyer_id, 100 FROM deals WHERE contract_number = 'RE-2026-DEMO1';

INSERT INTO deal_participants (deal_id, role, seller_id, share_percent)
SELECT d.deal_id, 'seller', p.seller_id, 100
FROM deals d
JOIN listings l ON l.listing_id = d.listing_id
JOIN properties p ON p.property_id = l.property_id
WHERE d.contract_number = 'RE-2026-DEMO1';

INSERT INTO deal_participants (deal_id, role, agent_id)
SELECT deal_id, 'agent', agent_id FROM deals WHERE contract_number = 'RE-2026-DEMO1';

INSERT INTO payments (deal_id, buyer_id, amount, payment_date, payment_method, payment_type, status)
SELECT deal_id, buyer_id, deal_price * 0.10, DATE '2026-11-27', 'card', 'deposit', 'completed'
FROM deals WHERE contract_number = 'RE-2026-DEMO1';

UPDATE listings SET status = 'reserved'
WHERE listing_id = (SELECT listing_id FROM deals WHERE contract_number = 'RE-2026-DEMO1');

UPDATE properties SET status = 'reserved'
WHERE property_id = (SELECT l.property_id FROM deals d JOIN listings l ON l.listing_id = d.listing_id
                     WHERE d.contract_number = 'RE-2026-DEMO1');

-- 4
INSERT INTO commissions (deal_id, agent_id, commission_rate, commission_amount, status)
SELECT d.deal_id, d.agent_id, a.commission_rate, ROUND(d.deal_price * a.commission_rate, 2), 'pending'
FROM deals d JOIN agents a ON a.agent_id = d.agent_id
WHERE d.contract_number = 'RE-2026-DEMO1';

SELECT d.contract_number, p.title, pa.city, l.status AS listing_status,
       v.status AS viewing_status, b.full_name AS buyer,
       a.first_name || ' ' || a.last_name AS agent,
       d.deal_price, pay.amount AS deposit_paid,
       c.commission_rate, c.commission_amount
FROM deals d
JOIN listings l ON l.listing_id = d.listing_id
JOIN properties p ON p.property_id = l.property_id
JOIN property_addresses pa ON pa.property_id = p.property_id
JOIN viewing_appointments v ON v.listing_id = l.listing_id AND v.buyer_id = d.buyer_id
JOIN buyers b ON b.buyer_id = d.buyer_id
JOIN agents a ON a.agent_id = d.agent_id
JOIN payments pay ON pay.deal_id = d.deal_id
JOIN commissions c ON c.deal_id = d.deal_id
WHERE d.contract_number = 'RE-2026-DEMO1';
