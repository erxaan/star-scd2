-- Star Schema для витрины данных

CREATE TABLE IF NOT EXISTS customer_dim (
    customer_dim_id SERIAL PRIMARY KEY,
    customer_id INTEGER NOT NULL,
    name VARCHAR(255) NOT NULL,
    email VARCHAR(255) NOT NULL,
    phone VARCHAR(50),
    effective_date DATE NOT NULL,
    expiry_date DATE,
    is_current BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_customer_dim_dates CHECK (effective_date <= COALESCE(expiry_date, CURRENT_DATE + INTERVAL '1 day')),
    CONSTRAINT chk_customer_dim_email CHECK (email LIKE '%@%')
);

CREATE TABLE IF NOT EXISTS product_dim (
    product_dim_id SERIAL PRIMARY KEY,
    product_id INTEGER NOT NULL,
    product_name VARCHAR(255) NOT NULL,
    category VARCHAR(100) NOT NULL,
    effective_date DATE NOT NULL,
    expiry_date DATE,
    is_current BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_product_dim_dates CHECK (effective_date <= COALESCE(expiry_date, CURRENT_DATE + INTERVAL '1 day'))
);

CREATE TABLE IF NOT EXISTS sales_fact (
    sale_fact_id SERIAL PRIMARY KEY,
    sale_id INTEGER NOT NULL UNIQUE,
    customer_dim_id INTEGER NOT NULL REFERENCES customer_dim(customer_dim_id),
    product_dim_id INTEGER NOT NULL REFERENCES product_dim(product_dim_id),
    sale_date DATE NOT NULL,
    amount DECIMAL(10, 2) NOT NULL,
    quantity INTEGER NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_sales_fact_amount CHECK (amount > 0),
    CONSTRAINT chk_sales_fact_quantity CHECK (quantity > 0),
    CONSTRAINT chk_sales_fact_date CHECK (sale_date <= CURRENT_DATE)
);

CREATE INDEX IF NOT EXISTS idx_customer_dim_customer_id ON customer_dim(customer_id);
CREATE INDEX IF NOT EXISTS idx_customer_dim_is_current ON customer_dim(is_current);
CREATE INDEX IF NOT EXISTS idx_customer_dim_effective_date ON customer_dim(effective_date);
CREATE INDEX IF NOT EXISTS idx_customer_dim_expiry_date ON customer_dim(expiry_date);
CREATE INDEX IF NOT EXISTS idx_customer_dim_customer_id_effective_expiry ON customer_dim(customer_id, effective_date, expiry_date);

CREATE INDEX IF NOT EXISTS idx_product_dim_product_id ON product_dim(product_id);
CREATE INDEX IF NOT EXISTS idx_product_dim_is_current ON product_dim(is_current);
CREATE INDEX IF NOT EXISTS idx_product_dim_effective_date ON product_dim(effective_date);
CREATE INDEX IF NOT EXISTS idx_product_dim_expiry_date ON product_dim(expiry_date);
CREATE INDEX IF NOT EXISTS idx_product_dim_product_id_effective_expiry ON product_dim(product_id, effective_date, expiry_date);

CREATE INDEX IF NOT EXISTS idx_sales_fact_customer_dim_id ON sales_fact(customer_dim_id);
CREATE INDEX IF NOT EXISTS idx_sales_fact_product_dim_id ON sales_fact(product_dim_id);
CREATE INDEX IF NOT EXISTS idx_sales_fact_sale_date ON sales_fact(sale_date);
CREATE INDEX IF NOT EXISTS idx_sales_fact_sale_id ON sales_fact(sale_id);
CREATE INDEX IF NOT EXISTS idx_sales_fact_amount ON sales_fact(amount);
CREATE INDEX IF NOT EXISTS idx_sales_fact_quantity ON sales_fact(quantity);
CREATE INDEX IF NOT EXISTS idx_sales_fact_date_customer_product ON sales_fact(sale_date, customer_dim_id, product_dim_id);

CREATE UNIQUE INDEX IF NOT EXISTS idx_customer_dim_current_unique ON customer_dim(customer_id) WHERE is_current = TRUE;
CREATE UNIQUE INDEX IF NOT EXISTS idx_product_dim_current_unique ON product_dim(product_id) WHERE is_current = TRUE;

