BEGIN;

CREATE TABLE users (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    business_name VARCHAR(150),
    email VARCHAR(255) NOT NULL,
    phone VARCHAR(20) NOT NULL,
    password_hash TEXT NOT NULL,
    role VARCHAR(20) NOT NULL DEFAULT 'business'
        CHECK (role IN ('business', 'courier', 'admin')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE UNIQUE INDEX ux_users_email_lower ON users (LOWER(email));

CREATE TABLE orders (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    tracking_number VARCHAR(30) NOT NULL UNIQUE,
    business_user_id BIGINT NOT NULL REFERENCES users(id),
    customer_name VARCHAR(100) NOT NULL,
    customer_phone VARCHAR(20) NOT NULL,
    pickup_address TEXT NOT NULL,
    dropoff_address TEXT NOT NULL,
    delivery_notes TEXT,
    package_description TEXT NOT NULL,
    package_weight_kg NUMERIC(8,2) CHECK (package_weight_kg > 0),
    preferred_delivery_at TIMESTAMPTZ NOT NULL,

    item_price NUMERIC(12,2) NOT NULL DEFAULT 0 CHECK (item_price >= 0),
    delivery_fee NUMERIC(12,2) NOT NULL DEFAULT 0 CHECK (delivery_fee >= 0),
    delivery_fee_payer VARCHAR(12) NOT NULL DEFAULT 'customer'
        CHECK (delivery_fee_payer IN ('customer', 'business')),
    payment_type VARCHAR(12) NOT NULL DEFAULT 'cod'
        CHECK (payment_type IN ('cod', 'prepaid')),

    total_customer_price NUMERIC(12,2) GENERATED ALWAYS AS (
        item_price + CASE WHEN delivery_fee_payer = 'customer'
            THEN delivery_fee ELSE 0 END
    ) STORED,

    cod_amount NUMERIC(12,2) GENERATED ALWAYS AS (
        CASE WHEN payment_type = 'cod' THEN
            item_price + CASE WHEN delivery_fee_payer = 'customer'
                THEN delivery_fee ELSE 0 END
        ELSE 0 END
    ) STORED,
    cod_collected_at TIMESTAMPTZ,

    status VARCHAR(20) NOT NULL DEFAULT 'pending'
        CHECK (status IN ('pending', 'assigned', 'picked_up',
                          'in_transit', 'delivered', 'cancelled')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_orders_owner ON orders(business_user_id);
CREATE INDEX idx_orders_status ON orders(status);

CREATE TABLE courier_assignments (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    order_id BIGINT NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
    courier_id BIGINT NOT NULL REFERENCES users(id),
    assigned_by BIGINT NOT NULL REFERENCES users(id),
    status VARCHAR(20) NOT NULL DEFAULT 'pending'
        CHECK (status IN ('pending', 'accepted', 'declined', 'reassigned')),
    assigned_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    responded_at TIMESTAMPTZ
);

CREATE INDEX idx_assignments_courier ON courier_assignments(courier_id);
CREATE INDEX idx_assignments_order ON courier_assignments(order_id);
CREATE UNIQUE INDEX ux_one_active_assignment_per_order
    ON courier_assignments(order_id)
    WHERE status IN ('pending', 'accepted');

CREATE TABLE order_status_history (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    order_id BIGINT NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
    old_status VARCHAR(20)
        CHECK (old_status IS NULL OR old_status IN (
            'pending', 'assigned', 'picked_up',
            'in_transit', 'delivered', 'cancelled')),
    new_status VARCHAR(20) NOT NULL
        CHECK (new_status IN ('pending', 'assigned', 'picked_up',
                              'in_transit', 'delivered', 'cancelled')),
    changed_by BIGINT NOT NULL REFERENCES users(id),
    notes TEXT,
    changed_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_history_order_time
    ON order_status_history(order_id, changed_at DESC);

COMMIT;
