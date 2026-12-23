-- tenants can exist without a client
-- client cannot exist without a tenant

-- tenant is the service company using AG / a client is the company's customer.
CREATE TABLE tenants (
    tenant_id BIGINT GENERATED ALWAYS AS IDENTITY
    PRIMARY KEY
);

CREATE TABLE employees (
    employee_id BIGINT GENERATED ALWAYS AS IDENTITY
    PRIMARY KEY,

    employee_name TEXT NOT NULL,
    tenant_id BIGINT NOT NULL,

    CONSTRAINT fk_employee_tenant
        FOREIGN KEY (tenant_id)
        REFERENCES tenants (tenant_id),

    UNIQUE (tenant_id, employee_id)


);

CREATE TABLE clients (
    client_id BIGINT GENERATED ALWAYS AS IDENTITY
    PRIMARY KEY,
    name TEXT NOT NULL,

    CONSTRAINT fk_clients_tenant
            FOREIGN KEY (tenant_id)
            REFERENCES tenants (tenant_id),
    UNIQUE (tenant_id, client_id),

    tenant_id BIGINT NOT NULL

);

CREATE TABLE jobs (
    job_id BIGINT GENERATED ALWAYS AS IDENTITY
    PRIMARY KEY,
    client_id BIGINT NOT NULL
    REFERENCES clients(client_id),

    CONSTRAINT fk_jobs_clients
            FOREIGN KEY (tenant_id, client_id)
            REFERENCES clients(tenant_id, client_id),

    status TEXT NOT NULL CHECK (status IN ('open', 'completed', 'cancelled')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    completed_at TIMESTAMPTZ,
    expected_price_cents INTEGER NOT NULL CHECK (expected_price_cents >= 0),

    UNIQUE (tenant_id, job_id),

    tenant_id BIGINT NOT NULL,

    assigned_to BIGINT NOT NULL,
    CONSTRAINT fk_jobs_assignment
            FOREIGN KEY (tenant_id, assigned_to)
            REFERENCES employees (tenant_id, employee_id)
);

CREATE TABLE invoices (
    invoice_id INTEGER GENERATED ALWAYS AS IDENTITY
    PRIMARY KEY,
    job_id BIGINT NOT NULL,
    tenant_id BIGINT NOT NULL,

    -- A repeated billing reference can reveal a duplicate charge.
    reference TEXT NOT NULL CHECK (reference ~ '[^[:space:]]'),
    amount_cents INTEGER NOT NULL CHECK (amount_cents >= 0),
    transaction_type TEXT NOT NULL CHECK (transaction_type IN ('charge', 'credit')),
    status TEXT NOT NULL CHECK (status IN ('pending', 'posted', 'void')),
    issued_at TIMESTAMPTZ NOT NULL,

    CONSTRAINT fk_invoices_job
        FOREIGN KEY (tenant_id, job_id)
        REFERENCES jobs (tenant_id, job_id)
);

CREATE TABLE service_notes (
    service_note_id INTEGER GENERATED ALWAYS AS IDENTITY
    PRIMARY KEY,
    job_id BIGINT NOT NULL,
    tenant_id BIGINT NOT NULL,
    note_text TEXT NOT NULL CHECK (note_text ~ '[^[:space:]]'),
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_service_notes_job
        FOREIGN KEY (tenant_id, job_id)
        REFERENCES jobs (tenant_id, job_id)
);

CREATE TABLE financial_margins (
    financial_margin_id INTEGER GENERATED ALWAYS AS IDENTITY
    PRIMARY KEY,
    job_id BIGINT NOT NULL,
    tenant_id BIGINT NOT NULL,
    cost_cents INTEGER NOT NULL CHECK (cost_cents >= 0),

    CONSTRAINT fk_financial_margins_job
        FOREIGN KEY (tenant_id, job_id)
        REFERENCES jobs (tenant_id, job_id)
);
