-- FORM & FIELD - Migration 001: Core tables
-- Run this file first in the form_field_db database.
-- Contains exactly seven Phase 2 tables: users, user_profiles, categories, brands,
-- products, product_images and product_variants.
-- Requires MySQL 8.0.16+ for enforced CHECK constraints.

CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    -- Unique identifier for each user.

    email VARCHAR(254) NOT NULL UNIQUE,
    -- User email address; must be unique.
    -- Used as the login identity.

    password_hash VARCHAR(255) NOT NULL,
    -- Securely hashed password.
    -- Never store plain-text passwords.

    first_name VARCHAR(100) NOT NULL,
    -- User's first name.

    last_name VARCHAR(100) NOT NULL,
    -- User's last name.

    is_staff BOOLEAN NOT NULL DEFAULT FALSE,
    -- TRUE identifies staff users.
    -- FALSE identifies regular users.
    -- This flag alone is not a complete authorization system.

    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    -- Automatically records account creation time.

    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP
    -- Automatically updates when this user record changes.

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE user_profiles (
    id INT AUTO_INCREMENT PRIMARY KEY,
    -- Unique profile identifier.

    user_id INT NOT NULL UNIQUE,
    -- References the user who owns this profile.
    -- UNIQUE ensures at most one profile per user.

    phone VARCHAR(20),
    -- Optional contact phone number.

    date_of_birth DATE,
    -- Optional date of birth.

    profile_image VARCHAR(500),
    -- Optional profile image URL or stored file path.

    FOREIGN KEY (user_id)
        REFERENCES users(id)
        ON DELETE CASCADE
    -- Automatically delete the profile when its user is deleted.

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE categories (
    id INT AUTO_INCREMENT PRIMARY KEY,
    -- Unique category identifier.

    name VARCHAR(150) NOT NULL,
    -- Category name, such as Furniture or Lighting.

    slug VARCHAR(180) NOT NULL UNIQUE,
    -- Unique URL-friendly category identifier.

    description TEXT,
    -- Optional category description.

    image VARCHAR(500),
    -- Optional category image URL or file path.

    parent_id INT,
    -- References another category when this is a subcategory.
    -- NULL indicates a top-level category.

    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    -- TRUE means the category is active.
    -- FALSE means the category is inactive.

    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    -- Category creation time.

    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,
    -- Last category modification time.

    FOREIGN KEY (parent_id)
        REFERENCES categories(id)
        ON DELETE SET NULL,
    -- Preserve subcategories when their parent is deleted.
    -- Their parent_id becomes NULL.

    INDEX idx_categories_parent (parent_id),
    -- Improve parent and child category lookups.

    INDEX idx_categories_active (is_active)
    -- Improve filtering by active status.

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE brands (
    id INT AUTO_INCREMENT PRIMARY KEY,
    -- Unique brand identifier.

    name VARCHAR(150) NOT NULL,
    -- Brand name.

    slug VARCHAR(180) NOT NULL UNIQUE,
    -- Unique URL-friendly brand identifier.

    description TEXT,
    -- Optional brand description.

    logo VARCHAR(500),
    -- Optional brand logo URL or file path.

    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    -- Indicates whether the brand is active.

    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    -- Brand creation time.

    INDEX idx_brands_active (is_active)
    -- Improve filtering by brand active status.

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE products (
    id INT AUTO_INCREMENT PRIMARY KEY,
    -- Unique product identifier.

    name VARCHAR(255) NOT NULL,
    -- Product display name.

    slug VARCHAR(280) NOT NULL UNIQUE,
    -- Unique URL-friendly product name.

    description TEXT,
    -- Full product description.

    short_description VARCHAR(500),
    -- Short product summary.

    category_id INT NOT NULL,
    -- Mandatory category associated with the product.

    brand_id INT,
    -- Optional brand associated with the product.

    price DECIMAL(10,2) NOT NULL,
    -- Original/base product price.

    discount_price DECIMAL(10,2),
    -- Optional discounted product price.

    stock INT NOT NULL DEFAULT 0,
    -- Base product stock quantity.
    -- When variants are used, variant stock should be authoritative.

    sku VARCHAR(100) NOT NULL UNIQUE,
    -- Unique stock-keeping unit for the base product.

    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    -- Controls product availability.

    is_featured BOOLEAN NOT NULL DEFAULT FALSE,
    -- Identifies featured products.

    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    -- Product creation time.

    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,
    -- Last product modification time.

    FOREIGN KEY (category_id)
        REFERENCES categories(id)
        ON DELETE RESTRICT,
    -- Prevent deletion of categories containing products.

    FOREIGN KEY (brand_id)
        REFERENCES brands(id)
        ON DELETE SET NULL,
    -- Preserve products when their brand is deleted.

    CHECK (price > 0),
    -- Product price must be positive.

    CHECK (
        discount_price IS NULL
        OR (discount_price > 0 AND discount_price < price)
    ),
    -- Discount price must be positive and below original price.

    CHECK (stock >= 0),
    -- Stock cannot be negative.

    INDEX idx_products_category (category_id),
    -- Improve category-based product retrieval.

    INDEX idx_products_brand (brand_id),
    -- Improve brand-based product retrieval.

    INDEX idx_products_active (is_active),
    -- Improve active product filtering.

    INDEX idx_products_featured (is_featured),
    -- Improve featured product retrieval.

    INDEX idx_products_created (created_at)
    -- Improve date-based sorting.

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE product_images (
    id INT AUTO_INCREMENT PRIMARY KEY,
    -- Unique product image identifier.

    product_id INT NOT NULL,
    -- Product associated with this image.

    image VARCHAR(500) NOT NULL,
    -- Image URL or stored file path.

    alt_text VARCHAR(255),
    -- Alternative text for accessibility.

    is_primary BOOLEAN NOT NULL DEFAULT FALSE,
    -- Identifies the primary product image.

    display_order INT NOT NULL DEFAULT 0,
    -- Controls image display sequence.

    FOREIGN KEY (product_id)
        REFERENCES products(id)
        ON DELETE CASCADE,
    -- Delete product images when their product is deleted.

    CHECK (display_order >= 0),
    -- Display order cannot be negative.

    INDEX idx_product_images_product (product_id)
    -- Improve product image lookups.

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE product_variants (
    id INT AUTO_INCREMENT PRIMARY KEY,
    -- Unique variant identifier.

    product_id INT NOT NULL,
    -- Product associated with this variant.

    name VARCHAR(150) NOT NULL,
    -- Variant name, such as Large, Red, or 128GB.

    sku VARCHAR(100) NOT NULL UNIQUE,
    -- Unique SKU for this specific variant.

    price DECIMAL(10,2) NOT NULL,
    -- Final selling price of this variant.

    stock INT NOT NULL DEFAULT 0,
    -- Available stock for this variant.

    FOREIGN KEY (product_id)
        REFERENCES products(id)
        ON DELETE CASCADE,
    -- Delete variants when their product is deleted.

    CHECK (price > 0),
    -- Variant price must be positive.

    CHECK (stock >= 0),
    -- Variant stock cannot be negative.

    INDEX idx_variants_product (product_id)
    -- Improve product variant lookups.

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
