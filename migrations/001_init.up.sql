BEGIN;

CREATE TABLE users (
    id            BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name          TEXT   NOT NULL UNIQUE,
    balance_paise BIGINT NOT NULL CHECK (balance_paise >= 0)
);

CREATE TABLE dishes (
    id          BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name        TEXT   NOT NULL UNIQUE,
    price_paise BIGINT NOT NULL CHECK (price_paise > 0)
);

CREATE TABLE dish_windows (
    dish_id      BIGINT      NOT NULL REFERENCES dishes(id),
    window_start TIMESTAMPTZ NOT NULL,
    sold         INT         NOT NULL DEFAULT 0,
    max_portions INT         NOT NULL,
    PRIMARY KEY (dish_id, window_start),
    CHECK (sold >= 0 AND sold <= max_portions)
);

CREATE TABLE orders (
    id              BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id         BIGINT      NOT NULL REFERENCES users(id),
    idempotency_key UUID        NOT NULL,
    status          TEXT        NOT NULL DEFAULT 'PLACED'
        CHECK (status IN ('PLACED', 'CONFIRMED', 'PREPARING', 'READY', 'CANCELLED')),
    total_paise     BIGINT      NOT NULL CHECK (total_paise > 0),
    window_start    TIMESTAMPTZ NOT NULL,
    cancel_until    TIMESTAMPTZ NOT NULL,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    UNIQUE (user_id, idempotency_key)
);

CREATE TABLE order_items (
    order_id         BIGINT NOT NULL REFERENCES orders(id),
    dish_id          BIGINT NOT NULL REFERENCES dishes(id),
    quantity         INT    NOT NULL CHECK (quantity > 0),
    unit_price_paise BIGINT NOT NULL CHECK (unit_price_paise > 0),
    PRIMARY KEY (order_id, dish_id)
);

CREATE TABLE wallet_ledger (
    id           BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id      BIGINT      NOT NULL REFERENCES users(id),
    order_id     BIGINT      REFERENCES orders(id),
    type         TEXT        NOT NULL CHECK (type IN ('OPENING', 'DEBIT', 'REFUND')),
    amount_paise BIGINT      NOT NULL CHECK (amount_paise > 0),
    created_at   TIMESTAMPTZ NOT NULL DEFAULT now(),
    CHECK (type = 'OPENING' OR order_id IS NOT NULL),
    UNIQUE (order_id, type)
);

COMMIT;