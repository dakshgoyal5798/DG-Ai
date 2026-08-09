-- DG AI System — Sample Data Seed
-- Run this after the schema is created by Spring Boot (ddl-auto=update)

-- Wait for tables to be created by Hibernate, then insert demo data

-- Demo user (password: demo123)
INSERT INTO users (email, password, name, role, created_at)
VALUES (
  'demo@dgai.com',
  '$2a$10$xn3LI/AjqicFYZFruSwve.681477XaVNaUQbr1gioaWPn4t1KbCXi',
  'Rajesh Kumar',
  'USER',
  NOW()
) ON CONFLICT (email) DO NOTHING;

-- Sample claims (inserted after user exists)
DO $$
DECLARE
  uid BIGINT;
BEGIN
  SELECT id INTO uid FROM users WHERE email = 'demo@dgai.com';

  INSERT INTO claims (user_id, company_name, amount, issue_type, status, risk_level, priority_score, contact_email, notes, created_date, last_followup_date, created_at, updated_at)
  VALUES
    (uid, 'Reliance Retail', 284500, 'GST Mismatch', 'FOLLOW_UP', 'HIGH', 92, 'accounts@ril.com',
     'GST input credit pending from Q2. Multiple reminders sent.', NOW() - INTERVAL '47 days', NOW() - INTERVAL '10 days', NOW(), NOW()),

    (uid, 'Tata Consumer Products', 156000, 'Expiry Returns', 'NEW', 'LOW', 34, 'finance@tataconsumer.com',
     'Batch 2024-03 expiry return claim filed.', NOW() - INTERVAL '12 days', NULL, NOW(), NOW()),

    (uid, 'D-Mart Stores', 92300, 'TDS Credit', 'FOLLOW_UP', 'HIGH', 88, 'tds@dmart.in',
     'TDS certificate not received for Q3.', NOW() - INTERVAL '61 days', NOW() - INTERVAL '15 days', NOW(), NOW()),

    (uid, 'BigBasket', 438000, 'Short Payment', 'FOLLOW_UP', 'HIGH', 95, 'payments@bigbasket.com',
     'Invoice INV-2024-0892 underpaid by 4,38,000.', NOW() - INTERVAL '78 days', NOW() - INTERVAL '7 days', NOW(), NOW()),

    (uid, 'Spencer''s Retail', 67500, 'Damage Claim', 'RESOLVED', 'MEDIUM', 45, 'claims@spencers.in',
     'Transit damage claim submitted with photos.', NOW() - INTERVAL '90 days', NOW() - INTERVAL '5 days', NOW(), NOW()),

    (uid, 'Metro Cash & Carry', 203000, 'Rate Difference', 'NEW', 'MEDIUM', 56, 'accounts@metro.in',
     'Rate correction request for Q4 purchase orders.', NOW() - INTERVAL '8 days', NULL, NOW(), NOW()),

    (uid, 'Walmart India (Flipkart)', 511000, 'GST Mismatch', 'PAID', 'LOW', 20, 'supplier@flipkart.com',
     'Resolved via arbitration. Full payment received.', NOW() - INTERVAL '120 days', NOW() - INTERVAL '2 days', NOW(), NOW())
  ON CONFLICT DO NOTHING;

END $$;
