BEGIN;

INSERT INTO users (name, balance_paise) VALUES
    ('Asha', 100000),
    ('Ravi', 100000),
    ('Meera', 100000);

INSERT INTO wallet_ledger (user_id, type, amount_paise)
SELECT id, 'OPENING', balance_paise FROM users;

INSERT INTO dishes (name, price_paise) VALUES
    ('Margherita Pizza', 20000),
    ('Veg Burger', 12000),
    ('Paneer Tikka', 18000),
    ('Masala Dosa', 9000),
    ('Chole Bhature', 11000),
    ('Veg Biryani', 16000),
    ('Hakka Noodles', 13000),
    ('Pav Bhaji', 10000),
    ('Momos', 8000),
    ('Gulab Jamun', 5000);

COMMIT;