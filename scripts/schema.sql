CREATE TABLE branches (
    id SERIAL PRIMARY KEY,
    branch_name VARCHAR(100) NOT NULL,
    branch_address VARCHAR(150) UNIQUE NOT NULL
);

CREATE TABLE customers (
    customer_id SERIAL PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    customer_phone VARCHAR(13) UNIQUE
);

CREATE TABLE categories (
    category_id SERIAL PRIMARY KEY,
    category_name VARCHAR(100) UNIQUE NOT NULL
);

CREATE TABLE pharmacists (
    pharmacist_id SERIAL PRIMARY KEY,
    pharmacist_name VARCHAR(100) NOT NULL,
    branch_id INTEGER NOT NULL REFERENCES branches(id) 
);

CREATE TABLE products (
    product_id SERIAL PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    unit_price NUMERIC(10, 2) NOT NULL CHECK (unit_price >= 0),
    category_id INTEGER NOT NULL REFERENCES categories(category_id)
);

CREATE TABLE sales (
    transaction_id SERIAL PRIMARY KEY,
    transaction_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    payment_method VARCHAR(100) NOT NULL CHECK (payment_method IN ('Cash', 'Card', 'InstaPay')),
    customer_id INTEGER REFERENCES customers(customer_id), 
    pharmacist_id INTEGER NOT NULL REFERENCES pharmacists(pharmacist_id),
    branch_id INTEGER NOT NULL REFERENCES branches(id)
);

CREATE TABLE sale_items (
    sale_items_id SERIAL PRIMARY KEY,
    transaction_id INTEGER NOT NULL REFERENCES sales(transaction_id),
    product_id INTEGER NOT NULL REFERENCES products(product_id),
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    price_at_sale NUMERIC(10,2) NOT NULL CHECK (price_at_sale >= 0)
);
