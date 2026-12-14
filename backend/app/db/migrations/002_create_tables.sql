-- FORM & FIELD - Migration 002: Commerce tables
-- Run this file only after Migration 001 succeeds.
-- Contains the remaining eleven tables from the supplied 18-table schema.
-- Foreign-key dependencies are kept in creation order.
-- Requires MySQL 8.0.16+ for enforced CHECK constraints.

CREATE TABLE addresses (
    id INT AUTO_INCREMENT PRIMARY KEY,
    -- Unique address identifier.

    user_id INT NOT NULL,
    -- User who owns this address.

    address_type VARCHAR(20) NOT NULL DEFAULT 'home',
    -- Address category: home, office, or other.

    recipient_name VARCHAR(150) NOT NULL,
    -- Name of the person receiving the delivery.

    phone VARCHAR(20) NOT NULL,
    -- Contact number for delivery.

    address_line_1 VARCHAR(255) NOT NULL,
    -- House number, building name, or street address.

    address_line_2 VARCHAR(255),
    -- Optional apartment, landmark, or additional address details.

    city VARCHAR(100) NOT NULL,
    -- Delivery city.

    state VARCHAR(100) NOT NULL,
    -- State or region.

    postal_code VARCHAR(20) NOT NULL,
    -- Postal code or PIN code.

    country VARCHAR(100) NOT NULL DEFAULT 'India',
    -- Country of the delivery address.

    is_default BOOLEAN NOT NULL DEFAULT FALSE,
    -- Identifies the customer's preferred delivery address.
    -- Application logic must ensure only one default address per user.

    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    -- Address creation time.

    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,
    -- Last modification time.

    FOREIGN KEY (user_id)
        REFERENCES users(id)
        ON DELETE CASCADE,
    -- Delete addresses when the owning user is deleted.

    CHECK (address_type IN ('home', 'office', 'other')),
    -- Restrict address types to supported values.

    INDEX idx_addresses_user (user_id),
    -- Improve retrieval of addresses belonging to a user.

    INDEX idx_addresses_default (user_id, is_default)
    -- Improve retrieval of the default address for a user.

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE carts (
    id INT AUTO_INCREMENT PRIMARY KEY,
    -- Unique cart identifier.

    user_id INT NOT NULL UNIQUE,
    -- User who owns the cart.
    -- UNIQUE ensures at most one cart per user.

    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    -- Cart creation time.

    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,
    -- Last cart record modification time.

    FOREIGN KEY (user_id)
        REFERENCES users(id)
        ON DELETE CASCADE
    -- Delete the cart when its user is deleted.

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE cart_items (
    id INT AUTO_INCREMENT PRIMARY KEY,
    -- Unique cart item identifier.

    cart_id INT NOT NULL,
    -- Cart containing this item.

    product_id INT NOT NULL,
    -- Product added to the cart.

    variant_id INT,
    -- Optional selected product variant.

    quantity INT NOT NULL DEFAULT 1,
    -- Number of units selected.

    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    -- When the product was added.

    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,
    -- When the cart item was last modified.

    FOREIGN KEY (cart_id)
        REFERENCES carts(id)
        ON DELETE CASCADE,
    -- Delete cart items when their cart is deleted.

    FOREIGN KEY (product_id)
        REFERENCES products(id)
        ON DELETE CASCADE,
    -- Delete cart items when their product is deleted.

    FOREIGN KEY (variant_id)
        REFERENCES product_variants(id)
        ON DELETE SET NULL,
    -- Clear the variant reference if the variant is deleted.

    CHECK (quantity > 0),
    -- Quantity must be positive.

    UNIQUE (cart_id, product_id, variant_id),
    -- Prevent duplicate product/variant combinations.
    -- IMPORTANT: MySQL UNIQUE permits multiple NULL values.
    -- Additional handling is required for variant_id IS NULL.

    INDEX idx_cart_items_cart (cart_id),
    -- Improve cart item lookups.

    INDEX idx_cart_items_product (product_id)
    -- Improve product-based cart item lookups.

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE wishlists (
    id INT AUTO_INCREMENT PRIMARY KEY,
    -- Unique wishlist identifier.

    user_id INT NOT NULL UNIQUE,
    -- User who owns this wishlist.
    -- UNIQUE ensures at most one wishlist per user.

    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    -- Wishlist creation time.

    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,
    -- Last wishlist record modification time.

    FOREIGN KEY (user_id)
        REFERENCES users(id)
        ON DELETE CASCADE
    -- Delete the wishlist when its user is deleted.

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE wishlist_items (
    id INT AUTO_INCREMENT PRIMARY KEY,
    -- Unique wishlist item identifier.

    wishlist_id INT NOT NULL,
    -- Wishlist containing this product.

    product_id INT NOT NULL,
    -- Product saved by the customer.

    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    -- When the product was saved.

    FOREIGN KEY (wishlist_id)
        REFERENCES wishlists(id)
        ON DELETE CASCADE,
    -- Delete saved items when the wishlist is deleted.

    FOREIGN KEY (product_id)
        REFERENCES products(id)
        ON DELETE CASCADE,
    -- Delete saved items when the product is deleted.

    UNIQUE (wishlist_id, product_id),
    -- Prevent saving the same product twice in one wishlist.

    INDEX idx_wishlist_items_product (product_id)
    -- Improve product-based wishlist lookups.

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE reviews (
    id INT AUTO_INCREMENT PRIMARY KEY,
    -- Unique review identifier.

    user_id INT NOT NULL,
    -- Customer who submitted the review.

    product_id INT NOT NULL,
    -- Product being reviewed.

    rating TINYINT NOT NULL,
    -- Product rating from 1 to 5.

    title VARCHAR(200),
    -- Optional review title.

    comment TEXT,
    -- Optional written customer feedback.

    is_verified_purchase BOOLEAN NOT NULL DEFAULT FALSE,
    -- Indicates whether the purchase was verified.
    -- Must be set through backend purchase verification.

    is_approved BOOLEAN NOT NULL DEFAULT FALSE,
    -- Review moderation status.
    -- New reviews require approval by default.

    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    -- Review submission time.

    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,
    -- Last review modification time.

    FOREIGN KEY (user_id)
        REFERENCES users(id)
        ON DELETE CASCADE,
    -- Delete reviews when their user is deleted.

    FOREIGN KEY (product_id)
        REFERENCES products(id)
        ON DELETE CASCADE,
    -- Delete reviews when their product is deleted.

    CHECK (rating BETWEEN 1 AND 5),
    -- Rating must be between 1 and 5.

    UNIQUE (user_id, product_id),
    -- Allow only one review per user for each product.

    INDEX idx_reviews_product (product_id),
    -- Improve product review retrieval.

    INDEX idx_reviews_approved (is_approved)
    -- Improve filtering by review approval status.

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE orders (
    id INT AUTO_INCREMENT PRIMARY KEY,
    -- Unique internal order identifier.

    order_number VARCHAR(50) NOT NULL UNIQUE,
    -- Unique customer-facing order number.

    user_id INT NOT NULL,
    -- Customer who placed the order.

    status VARCHAR(30) NOT NULL DEFAULT 'pending',
    -- Order lifecycle status:
    -- pending, confirmed, processing, shipped,
    -- delivered, cancelled, refunded.

    subtotal DECIMAL(10,2) NOT NULL,
    -- Total value of order items before adjustments.

    discount_amount DECIMAL(10,2) NOT NULL DEFAULT 0,
    -- Total discount applied to the order.

    shipping_amount DECIMAL(10,2) NOT NULL DEFAULT 0,
    -- Shipping charges.

    tax_amount DECIMAL(10,2) NOT NULL DEFAULT 0,
    -- Applicable tax amount.

    total_amount DECIMAL(10,2) NOT NULL,
    -- Final order amount payable.

    -- SHIPPING ADDRESS SNAPSHOT:
    -- Preserve delivery details as they existed at order placement.

    recipient_name VARCHAR(150) NOT NULL,
    -- Delivery recipient name.

    phone VARCHAR(20) NOT NULL,
    -- Delivery contact number.

    address_line_1 VARCHAR(255) NOT NULL,
    -- Primary delivery address.

    address_line_2 VARCHAR(255),
    -- Optional additional delivery address.

    city VARCHAR(100) NOT NULL,
    -- Delivery city.

    state VARCHAR(100) NOT NULL,
    -- Delivery state.

    postal_code VARCHAR(20) NOT NULL,
    -- Delivery postal code.

    country VARCHAR(100) NOT NULL,
    -- Delivery country.

    notes TEXT,
    -- Optional customer order notes.

    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    -- Order placement time.

    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,
    -- Last order modification time.

    FOREIGN KEY (user_id)
        REFERENCES users(id)
        ON DELETE RESTRICT,
    -- Prevent deleting a customer who has historical orders.

    CHECK (subtotal >= 0),
    -- Subtotal cannot be negative.

    CHECK (discount_amount >= 0),
    -- Discount cannot be negative.

    CHECK (shipping_amount >= 0),
    -- Shipping charges cannot be negative.

    CHECK (tax_amount >= 0),
    -- Tax cannot be negative.

    CHECK (total_amount >= 0),
    -- Total cannot be negative.

    CHECK (status IN (
        'pending',
        'confirmed',
        'processing',
        'shipped',
        'delivered',
        'cancelled',
        'refunded'
    )),
    -- Restrict order status to supported values.

    INDEX idx_orders_user (user_id),
    -- Improve customer order history retrieval.

    INDEX idx_orders_status (status),
    -- Improve order status filtering.

    INDEX idx_orders_created (created_at)
    -- Improve date-based order retrieval and sorting.

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE order_items (
    id INT AUTO_INCREMENT PRIMARY KEY,
    -- Unique order item identifier.

    order_id INT NOT NULL,
    -- Order containing this item.

    product_id INT,
    -- Reference to the original product.
    -- Nullable to preserve order history if product is deleted.

    variant_id INT,
    -- Reference to the original variant, if applicable.
    -- Nullable to preserve order history if variant is deleted.

    product_name VARCHAR(255) NOT NULL,
    -- Historical product name at purchase time.

    variant_name VARCHAR(150),
    -- Historical variant name at purchase time.

    sku VARCHAR(100) NOT NULL,
    -- Historical SKU at purchase time.

    quantity INT NOT NULL,
    -- Number of units purchased.

    unit_price DECIMAL(10,2) NOT NULL,
    -- Price per unit at the time of purchase.

    subtotal DECIMAL(10,2) NOT NULL,
    -- Total amount for this order item.

    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    -- Order item creation time.

    FOREIGN KEY (order_id)
        REFERENCES orders(id)
        ON DELETE CASCADE,
    -- Delete order items when their order is deleted.

    FOREIGN KEY (product_id)
        REFERENCES products(id)
        ON DELETE SET NULL,
    -- Preserve historical item information if product is deleted.

    FOREIGN KEY (variant_id)
        REFERENCES product_variants(id)
        ON DELETE SET NULL,
    -- Preserve historical item information if variant is deleted.

    CHECK (quantity > 0),
    -- Purchased quantity must be positive.

    CHECK (unit_price >= 0),
    -- Historical unit price cannot be negative.

    CHECK (subtotal >= 0),
    -- Order item subtotal cannot be negative.

    INDEX idx_order_items_order (order_id),
    -- Improve order item retrieval.

    INDEX idx_order_items_product (product_id)
    -- Improve product-based order history lookups.

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE payments (
    id INT AUTO_INCREMENT PRIMARY KEY,
    -- Unique payment identifier.

    order_id INT NOT NULL,
    -- Order associated with this payment.

    payment_reference VARCHAR(100) NOT NULL UNIQUE,
    -- Unique internal payment reference.

    gateway_transaction_id VARCHAR(150),
    -- Payment gateway transaction identifier.
    -- NULL when no gateway transaction has been created.

    payment_method VARCHAR(50) NOT NULL,
    -- Payment method:
    -- card, upi, net_banking, wallet, etc.

    amount DECIMAL(10,2) NOT NULL,
    -- Amount involved in this payment attempt.

    currency VARCHAR(3) NOT NULL DEFAULT 'INR',
    -- Three-character currency code.

    status VARCHAR(30) NOT NULL DEFAULT 'pending',
    -- Payment lifecycle:
    -- pending, processing, successful, failed, refunded.

    paid_at TIMESTAMP NULL,
    -- Time when payment was successfully completed.

    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    -- Payment record creation time.

    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,
    -- Last payment record modification time.

    FOREIGN KEY (order_id)
        REFERENCES orders(id)
        ON DELETE RESTRICT,
    -- Prevent deleting orders associated with payments.

    CHECK (amount > 0),
    -- Payment amount must be positive.

    CHECK (status IN (
        'pending',
        'processing',
        'successful',
        'failed',
        'refunded'
    )),
    -- Restrict payment status to supported values.

    UNIQUE (gateway_transaction_id),
    -- Prevent duplicate non-NULL gateway transaction IDs.

    INDEX idx_payments_order (order_id),
    -- Improve payment retrieval by order.

    INDEX idx_payments_status (status)
    -- Improve filtering by payment status.

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE coupons (
    id INT AUTO_INCREMENT PRIMARY KEY,
    -- Unique coupon identifier.

    code VARCHAR(50) NOT NULL UNIQUE,
    -- Unique promotional code entered during checkout.

    discount_type VARCHAR(20) NOT NULL,
    -- Discount type: percentage or fixed.

    discount_value DECIMAL(10,2) NOT NULL,
    -- Percentage value or fixed monetary discount.

    min_order_amount DECIMAL(10,2) NOT NULL DEFAULT 0,
    -- Minimum order amount required to use the coupon.

    max_discount_amount DECIMAL(10,2),
    -- Optional maximum discount for percentage coupons.

    usage_limit INT,
    -- Optional maximum total coupon usage.
    -- NULL means no configured limit.

    per_user_limit INT,
    -- Optional maximum usage per customer.
    -- NULL means no configured limit.

    starts_at DATETIME,
    -- Coupon activation date and time.

    expires_at DATETIME,
    -- Coupon expiration date and time.

    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    -- Indicates whether the coupon is enabled.

    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    -- Coupon creation time.

    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,
    -- Last coupon modification time.

    CHECK (discount_type IN ('percentage', 'fixed')),
    -- Restrict discount types.

    CHECK (discount_value > 0),
    -- Discount value must be positive.

    CHECK (min_order_amount >= 0),
    -- Minimum order amount cannot be negative.

    CHECK (
        max_discount_amount IS NULL
        OR max_discount_amount > 0
    ),
    -- Maximum discount must be positive when provided.

    CHECK (usage_limit IS NULL OR usage_limit > 0),
    -- Total usage limit must be positive when provided.

    CHECK (per_user_limit IS NULL OR per_user_limit > 0),
    -- Per-user usage limit must be positive when provided.

    INDEX idx_coupons_active (is_active),
    -- Improve active coupon filtering.

    INDEX idx_coupons_expiry (expires_at)
    -- Improve coupon expiration filtering.

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE checkout_attempts (
    id INT AUTO_INCREMENT PRIMARY KEY,
    -- Unique checkout attempt identifier.

    user_id INT NOT NULL,
    -- User initiating checkout.

    cart_id INT NOT NULL,
    -- Cart used for the checkout attempt.

    order_id INT,
    -- Optional order created from this checkout attempt.

    attempt_reference VARCHAR(100) NOT NULL UNIQUE,
    -- Unique checkout attempt reference.

    status VARCHAR(30) NOT NULL DEFAULT 'initiated',
    -- Checkout lifecycle:
    -- initiated, processing, completed, failed, abandoned.

    failure_reason TEXT,
    -- Optional explanation when checkout fails.

    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    -- Checkout attempt creation time.

    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,
    -- Last checkout attempt modification time.

    FOREIGN KEY (user_id)
        REFERENCES users(id)
        ON DELETE RESTRICT,
    -- Prevent deleting users with checkout history.

    FOREIGN KEY (cart_id)
        REFERENCES carts(id)
        ON DELETE RESTRICT,
    -- Prevent deleting carts referenced by checkout attempts.

    FOREIGN KEY (order_id)
        REFERENCES orders(id)
        ON DELETE SET NULL,
    -- Preserve checkout attempt if its associated order is deleted.

    CHECK (status IN (
        'initiated',
        'processing',
        'completed',
        'failed',
        'abandoned'
    )),
    -- Restrict checkout statuses to supported values.

    INDEX idx_checkout_user (user_id),
    -- Improve user checkout history retrieval.

    INDEX idx_checkout_cart (cart_id),
    -- Improve cart-based checkout lookups.

    INDEX idx_checkout_order (order_id),
    -- Improve order-based checkout lookups.

    INDEX idx_checkout_status (status)
    -- Improve checkout status filtering.

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
