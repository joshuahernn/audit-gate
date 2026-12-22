CREATE TABLE clients (
    client_id BIGINT GENERATED ALWAYS AS IDENTITY
    PRIMARY KEY, 
    name TEXT NOT NULL
);

CREATE TABLE jobs (
    job_id BIGINT GENERATED ALWAYS AS IDENTITY
    PRIMARY KEY,
    client_id BIGINT NOT NULL
    REFERENCES clients(client_id)
);

CREATE TABLE invoices (
    invoice_id INTEGER GENERATED ALWAYS AS IDENTITY
    PRIMARY KEY,
    job_id BIGINT NOT NULL
    REFERENCES jobs(job_id)
);

 CREATE TABLE service_notes (
    service_note_id INTEGER GENERATED ALWAYS AS IDENTITY
    PRIMARY KEY,

    job_id BIGINT NOT NULL
    REFERENCES jobs(job_id),

    note_text TEXT NOT NULL
 );


CREATE TABLE financial_margins (
    financial_margin_id INTEGER GENERATED ALWAYS AS IDENTITY
    PRIMARY KEY,
    job_id BIGINT NOT NULL
    REFERENCES jobs(job_id)

    ); 