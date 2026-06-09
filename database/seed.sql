INSERT INTO users (name, email) VALUES
    ('Alice Smith',   'alice@example.com'),
    ('Bob Johnson',   'bob@example.com'),
    ('Carol Williams','carol@example.com')
ON CONFLICT DO NOTHING;

INSERT INTO products (name, price, stock) VALUES
    ('Laptop',     999.99, 50),
    ('Headphones', 49.99,  200),
    ('Keyboard',   79.99,  150)
ON CONFLICT DO NOTHING;

INSERT INTO orders (user_id, product_id, quantity, total, status) VALUES
    (1, 1, 1, 999.99, 'completed'),
    (2, 2, 2,  99.98, 'pending'),
    (1, 3, 1,  79.99, 'shipped')
ON CONFLICT DO NOTHING;
