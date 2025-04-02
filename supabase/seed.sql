-- ============================================================
-- SpendBook — Seed Data
-- User: 0e247355-3060-4173-932a-0df31355bb9c
-- Month: Jan 2026
-- ============================================================

do $$
declare
  uid        uuid := '0e247355-3060-4173-932a-0df31355bb9c';
  cat_food   uuid;
  cat_trans  uuid;
  cat_shop   uuid;
  cat_salary uuid;
  cat_other  uuid;
  cat_rent   uuid;
  cat_health uuid;
  cat_invest uuid;
begin

  -- ── Categories ──────────────────────────────────────────────
  insert into public.categories (user_id, name) values
    (uid, 'Food & Dining'),
    (uid, 'Transport'),
    (uid, 'Shopping'),
    (uid, 'Salary'),
    (uid, 'Other'),
    (uid, 'Rent'),
    (uid, 'Health'),
    (uid, 'Investments')
  on conflict (user_id, name) do nothing;

  select id into cat_food   from public.categories where user_id = uid and name = 'Food & Dining';
  select id into cat_trans  from public.categories where user_id = uid and name = 'Transport';
  select id into cat_shop   from public.categories where user_id = uid and name = 'Shopping';
  select id into cat_salary from public.categories where user_id = uid and name = 'Salary';
  select id into cat_other  from public.categories where user_id = uid and name = 'Other';
  select id into cat_rent   from public.categories where user_id = uid and name = 'Rent';
  select id into cat_health from public.categories where user_id = uid and name = 'Health';
  select id into cat_invest from public.categories where user_id = uid and name = 'Investments';

  -- ── January 2026 ────────────────────────────────────────────
  insert into public.transactions (user_id, category_id, type, amount, note, date, time) values
    (uid, cat_salary, 'credit', 4800.00, 'January salary',           '2026-01-01', '09:00:00'),
    (uid, cat_invest, 'credit',  420.00, 'Quarterly dividend',       '2026-01-05', '11:00:00'),
    (uid, cat_other,  'credit',  150.00, 'Freelance payment',        '2026-01-18', '15:00:00'),
    (uid, cat_rent,   'debit',  1200.00, 'January rent',             '2026-01-02', '10:00:00'),
    (uid, cat_food,   'debit',    92.00, 'Weekly groceries',         '2026-01-04', '18:00:00'),
    (uid, cat_food,   'debit',    44.00, 'Lunch with colleagues',    '2026-01-09', '13:00:00'),
    (uid, cat_food,   'debit',    19.50, 'Coffee shop',              '2026-01-14', '08:30:00'),
    (uid, cat_food,   'debit',    35.00, 'Dinner out',               '2026-01-21', '19:30:00'),
    (uid, cat_trans,  'debit',    45.00, 'Monthly bus pass',         '2026-01-03', '08:00:00'),
    (uid, cat_trans,  'debit',    22.00, 'Uber rides',               '2026-01-17', '21:00:00'),
    (uid, cat_trans,  'debit',    30.00, 'Fuel',                     '2026-01-24', '16:00:00'),
    (uid, cat_shop,   'debit',    75.00, 'New Year sale haul',       '2026-01-06', '12:00:00'),
    (uid, cat_shop,   'debit',    55.00, 'Books & stationery',       '2026-01-15', '14:00:00'),
    (uid, cat_health, 'debit',    60.00, 'Gym membership',           '2026-01-01', '07:00:00'),
    (uid, cat_health, 'debit',    35.00, 'Vitamins & supplements',   '2026-01-10', '10:00:00'),
    (uid, cat_invest, 'debit',   300.00, 'ETF purchase',             '2026-01-15', '10:00:00'),
    (uid, cat_other,  'debit',    40.00, 'Phone bill',               '2026-01-20', '10:00:00'),
    (uid, cat_other,  'debit',    80.00, 'Electricity bill',         '2026-01-22', '11:00:00'),
    (uid, cat_other,  'credit',  120.00, 'Sold old gadgets',         '2026-01-25', '16:00:00'),
    (uid, cat_food,   'debit',    28.00, 'Grocery top-up',           '2026-01-28', '17:00:00');

end $$;
