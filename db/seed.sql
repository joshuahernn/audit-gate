-- Day 2: run after db/schema.sql in a fresh test database.
-- Amounts are cents. All visits use Pacific time in December 2026.
-- RETURNING captures the generated IDs, so the seed works even if IDs start above 1.
DO $seed$
DECLARE
    plumbing BIGINT;
    hvac BIGINT;

    maya BIGINT;
    luis BIGINT;
    nina BIGINT;
    andre BIGINT;

    dental BIGINT;
    market BIGINT;
    apartments BIGINT;
    print_shop BIGINT;
    storage BIGINT;
    bakery BIGINT;

    supply_line BIGINT;
    cooler_drain BIGINT;
    washer_valve BIGINT;
    flush_valve BIGINT;
    sink_visit BIGINT;
    pump_repair BIGINT;
    air_handler BIGINT;
    exhaust_fan BIGINT;
    thermostat BIGINT;
    duct_visit BIGINT;
BEGIN
    IF EXISTS (SELECT 1 FROM tenants) THEN
        RAISE EXCEPTION 'This seed needs an empty test database. Existing data was left in place.';
    END IF;

    -- The tenants table stores only IDs. These names identify the two companies here.
    INSERT INTO tenants DEFAULT VALUES RETURNING tenant_id INTO plumbing; -- Northline Plumbing
    INSERT INTO tenants DEFAULT VALUES RETURNING tenant_id INTO hvac;     -- Rainier Heating and Air

    INSERT INTO employees (tenant_id, employee_name)
    VALUES (plumbing, 'Maya Chen') RETURNING employee_id INTO maya;
    INSERT INTO employees (tenant_id, employee_name)
    VALUES (plumbing, 'Luis Ortega') RETURNING employee_id INTO luis;
    INSERT INTO employees (tenant_id, employee_name)
    VALUES (hvac, 'Nina Patel') RETURNING employee_id INTO nina;
    INSERT INTO employees (tenant_id, employee_name)
    VALUES (hvac, 'Andre Brooks') RETURNING employee_id INTO andre;

    INSERT INTO clients (tenant_id, name)
    VALUES (plumbing, 'Cedar Lane Dental') RETURNING client_id INTO dental;
    INSERT INTO clients (tenant_id, name)
    VALUES (plumbing, 'Harbor Street Market') RETURNING client_id INTO market;
    INSERT INTO clients (tenant_id, name)
    VALUES (plumbing, 'Juniper Court Apartments') RETURNING client_id INTO apartments;
    INSERT INTO clients (tenant_id, name)
    VALUES (hvac, 'Westbrook Print Shop') RETURNING client_id INTO print_shop;
    INSERT INTO clients (tenant_id, name)
    VALUES (hvac, 'Eastbank Storage') RETURNING client_id INTO storage;
    INSERT INTO clients (tenant_id, name)
    VALUES (hvac, 'Willow Creek Bakery') RETURNING client_id INTO bakery;

    -- Northline Plumbing: the missing $300 and the duplicate $300 offset each other.
    INSERT INTO jobs (tenant_id, client_id, assigned_to, status, expected_price_cents, created_at, completed_at)
    VALUES (plumbing, dental, maya, 'completed', 30000, '2026-12-01 08:10-08', '2026-12-02 11:40-08')
    RETURNING job_id INTO supply_line;

    INSERT INTO jobs (tenant_id, client_id, assigned_to, status, expected_price_cents, created_at, completed_at)
    VALUES (plumbing, market, luis, 'completed', 25000, '2026-12-03 07:30-08', '2026-12-03 10:15-08')
    RETURNING job_id INTO cooler_drain;

    INSERT INTO jobs (tenant_id, client_id, assigned_to, status, expected_price_cents, created_at, completed_at)
    VALUES (plumbing, apartments, maya, 'completed', 30000, '2026-12-07 09:15-08', '2026-12-08 14:05-08')
    RETURNING job_id INTO washer_valve;

    INSERT INTO jobs (tenant_id, client_id, assigned_to, status, expected_price_cents, created_at, completed_at)
    VALUES (plumbing, dental, luis, 'completed', 30000, '2026-12-10 12:20-08', '2026-12-10 16:35-08')
    RETURNING job_id INTO flush_valve;

    INSERT INTO jobs (tenant_id, client_id, assigned_to, status, expected_price_cents, created_at)
    VALUES (plumbing, apartments, luis, 'cancelled', 14500, '2026-12-14 08:45-08')
    RETURNING job_id INTO sink_visit;

    INSERT INTO jobs (tenant_id, client_id, assigned_to, status, expected_price_cents, created_at)
    VALUES (plumbing, market, maya, 'open', 42550, '2026-12-21 10:20-08')
    RETURNING job_id INTO pump_repair;

    -- Rainier Heating and Air: a $200 shortfall offsets a $50 excess and a $150 billed cancellation.
    INSERT INTO jobs (tenant_id, client_id, assigned_to, status, expected_price_cents, created_at, completed_at)
    VALUES (hvac, print_shop, nina, 'completed', 30000, '2026-12-02 09:00-08', '2026-12-04 10:30-08')
    RETURNING job_id INTO air_handler;

    INSERT INTO jobs (tenant_id, client_id, assigned_to, status, expected_price_cents, created_at, completed_at)
    VALUES (hvac, bakery, andre, 'completed', 50000, '2026-12-08 06:15-08', '2026-12-09 13:20-08')
    RETURNING job_id INTO exhaust_fan;

    INSERT INTO jobs (tenant_id, client_id, assigned_to, status, expected_price_cents, created_at, completed_at)
    VALUES (hvac, storage, nina, 'completed', 37550, '2026-12-11 08:25-08', '2026-12-14 15:10-08')
    RETURNING job_id INTO thermostat;

    INSERT INTO jobs (tenant_id, client_id, assigned_to, status, expected_price_cents, created_at)
    VALUES (hvac, print_shop, andre, 'cancelled', 15000, '2026-12-16 13:00-08')
    RETURNING job_id INTO duct_visit;

    -- Only posted entries count. Credits store a positive amount and reduce the total.
    INSERT INTO invoices (tenant_id, job_id, reference, amount_cents, transaction_type, status, issued_at)
    VALUES
        -- A $100 deposit and $200 balance cover the $300 supply line repair.
        (plumbing, supply_line, 'INV-1042', 10000, 'charge', 'posted', '2026-12-01 09:00-08'),
        (plumbing, supply_line, 'INV-1043', 20000, 'charge', 'posted', '2026-12-02 12:00-08'),
        -- A $50 credit brings the cooler drain charge down to the agreed $250.
        (plumbing, cooler_drain, 'INV-1044', 30000, 'charge', 'posted', '2026-12-03 10:30-08'),
        (plumbing, cooler_drain, 'CR-0081',   5000, 'credit', 'posted', '2026-12-04 08:40-08'),
        -- The washer valve job deliberately has no invoice. The flush valve was billed twice.
        (plumbing, flush_valve, 'INV-1045', 30000, 'charge', 'posted', '2026-12-10 16:45-08'),
        (plumbing, flush_valve, 'INV-1045', 30000, 'charge', 'posted', '2026-12-10 16:45-08'),
        (plumbing, sink_visit,  'INV-1046', 14500, 'charge', 'void',    '2026-12-14 09:00-08'),
        (plumbing, pump_repair, 'INV-1047', 42550, 'charge', 'pending', '2026-12-21 14:30-08'),

        -- A different company can legitimately use the same invoice number.
        (hvac, air_handler, 'INV-1042', 30000, 'charge', 'posted',  '2026-12-04 10:45-08'),
        (hvac, exhaust_fan, 'INV-1043', 30000, 'charge', 'posted',  '2026-12-09 13:45-08'),
        (hvac, exhaust_fan, 'INV-1044', 20000, 'charge', 'pending', '2026-12-09 13:50-08'),
        (hvac, thermostat,  'INV-1045', 42550, 'charge', 'posted',  '2026-12-14 15:30-08'),
        (hvac, duct_visit,  'INV-1046', 15000, 'charge', 'posted',  '2026-12-16 13:15-08');

    INSERT INTO service_notes (tenant_id, job_id, created_at, note_text)
    VALUES
        (plumbing, supply_line, '2026-12-01 08:50-08',
         'Isolated the leak under the sink in exam room 2. Office manager approved the deposit and a return visit before noon.'),
        (plumbing, supply_line, '2026-12-02 11:35-08',
         'Replaced the braided supply line. Both fittings stayed dry through a ten-minute pressure check.'),
        (plumbing, cooler_drain, '2026-12-03 10:10-08',
         'Cleared the produce cooler drain. Manager showed the service agreement that waives the $50 callout fee.'),
        (plumbing, washer_valve, '2026-12-08 14:00-08',
         'Replaced the seized shutoff valve in the laundry room. Ran a full fill cycle with the building manager.'),
        (plumbing, flush_valve, '2026-12-10 16:30-08',
         'Rebuilt the flush valve in the lobby restroom. Tested five flushes and left one signed work order at reception.'),
        (plumbing, sink_visit, '2026-12-14 09:25-08',
         'Property manager cleared the kitchen sink before dispatch and cancelled the visit. No callout fee applies.'),
        (plumbing, pump_repair, '2026-12-21 14:15-08',
         'Condensate pump failed the float test. Replacement is on order. Return visit scheduled for December 23.'),
        (hvac, air_handler, '2026-12-04 10:25-08',
         'Changed two filters in the press room air handler. Airflow at the far register is back within range.'),
        (hvac, exhaust_fan, '2026-12-09 13:15-08',
         'Fitted a new belt on the oven exhaust fan and checked motor current under load. Baker signed off on the repair.'),
        (hvac, thermostat, '2026-12-14 15:00-08',
         'Replaced the office thermostat. The site manager asked why a travel fee appeared after the fixed quote was approved.'),
        (hvac, duct_visit, '2026-12-16 14:00-08',
         'Customer cancelled the duct inspection before dispatch. Requested a refund of the prepaid visit fee.');

    -- Internal labor and materials, including work to date on the open repair.
    INSERT INTO financial_margins (tenant_id, job_id, cost_cents)
    VALUES
        (plumbing, supply_line,  13750),
        (plumbing, cooler_drain, 11250),
        (plumbing, washer_valve, 13540),
        (plumbing, flush_valve,  14200),
        (plumbing, sink_visit,       0),
        (plumbing, pump_repair,   3500),
        (hvac, air_handler,      12845),
        (hvac, exhaust_fan,      28400),
        (hvac, thermostat,       19380),
        (hvac, duct_visit,           0);
END;
$seed$;
