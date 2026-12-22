INSERT INTO clients (name)
VALUES
    ('Cedar Lane Dental'),
    ('Harbor Street Market'),
    ('Eastbank Storage'),
    ('Juniper Court Apartments'),
    ('Westbrook Print Shop');

INSERT INTO jobs (client_id)
SELECT client_id
FROM clients;

INSERT INTO invoices (job_id)
SELECT job_id
FROM jobs;

INSERT INTO service_notes (job_id, note_text)
SELECT jobs.job_id,
       CASE clients.name
           WHEN 'Cedar Lane Dental' THEN
               'Replaced the leaking supply line under the sink in exam room 2. Checked both fittings for leaks.'
           WHEN 'Harbor Street Market' THEN
               'Cleared the blocked drain in the produce cooler. Water now drains into the pan without pooling.'
           WHEN 'Eastbank Storage' THEN
               'Realigned the entry gate sensor and tested three open and close cycles with the site manager.'
           WHEN 'Juniper Court Apartments' THEN
               'Replaced the worn seal on the laundry room faucet. The tenant in unit 4B confirmed the drip stopped.'
           WHEN 'Westbrook Print Shop' THEN
               'Replaced two clogged filters in the press room air handler and verified airflow at the vents.'
       END
FROM jobs
JOIN clients ON clients.client_id = jobs.client_id;

INSERT INTO financial_margins (job_id)
SELECT job_id
FROM jobs;