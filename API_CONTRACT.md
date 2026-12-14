# Form & Field API contract · v1

This is the integration specification, not a backend solution.

The supplied React client calls real HTTP endpoints only. Implement the backend using FastAPI without changing these contracts.

Source of endpoint paths: `frontend/src/api/endpoints.js`.

All calls: `frontend/src/api/services.js` and token refresh in `axiosClient.js`.

## Universal conventions

Preserve all original API contract conventions:

- Base URL: `http://localhost:8000/api/`.
- All endpoint paths and trailing slashes remain unchanged.
- JSON request/response, UTF-8.
- GET and DELETE have no request body.
- PATCH modifies only submitted fields.
- PUT replaces all writable fields.
- Authentication: `Authorization: Bearer <access>`.
- Public means anonymous read allowed.
- Owner means authenticated and restricted to the current user's resources, including nested foreign keys.
- Staff requires `is_staff`; hiding UI is not security.
- IDs are positive integers.
- Money is a nonnegative decimal string with two places, in INR.
- Timestamps are ISO 8601 UTC; dates are YYYY-MM-DD.
- Images are absolute HTTP(S) URLs or null.
- Missing collections are `[]`, never null.
- Collections use page-number pagination, with 12 records per page.
- Preserve the exact pagination envelope, error structures and HTTP status conventions from the original contract.
- Owner-scoped resources must hide other users' IDs with 404.
- Client-supplied user, totals, privileged flags, timestamps, calculated ratings and payment status must be rejected as read-only.

## Exact response schemas

All original response schemas remain unchanged:

1. User, Profile and Session.
2. Category.
3. Brand.
4. Product, ProductImage and ProductVariant.
5. Cart and CartItem.
6. Wishlist and WishlistItem.
7. Address.
8. Review.
9. Order, OrderItem and Payment.

The exact field names, nesting, nullability, decimal formatting and examples in the original API contract are authoritative.

**Do not replace nested Product objects with IDs in read responses.**

Write schemas are separate from read schemas.

## Authentication endpoints

Preserve the exact original endpoints:

- POST `/auth/register/`
- POST `/auth/login/`
- POST `/auth/token/refresh/`
- GET `/auth/me/`
- POST `/auth/change-password/`
- GET `/profile/`
- PATCH `/profile/`

Implement using FastAPI routers, Pydantic request/response schemas, authentication dependencies and secure password hashing.

Use JWT access and refresh tokens.

Preserve the documented token response and frontend refresh behavior.

## Catalog endpoints

Preserve all original endpoints and methods:

- GET/POST `/categories/`
- GET/PUT/PATCH/DELETE `/categories/{id}/`
- GET/POST `/brands/`
- GET/PUT/PATCH/DELETE `/brands/{id}/`
- GET/POST `/products/`
- GET/PUT/PATCH/DELETE `/products/{id}/`

Implement with FastAPI routers, SQLAlchemy queries, Pydantic schemas and service-layer operations.

Use separate list, detail and write schemas.

Public catalog requests must show active resources only. Staff-only `include_inactive=true` must be enforced by backend authorization.

Nested product image and variant writes must be transactional and must reject child IDs belonging to another product.

## Filtering, searching and ordering

Preserve all original query parameters and their behavior:

- page
- search
- category
- brand
- min_price
- max_price
- is_featured
- in_stock
- on_sale
- ordering
- include_inactive

Implement filtering and ordering using validated FastAPI query parameters and SQLAlchemy queries.

Combine filters with AND semantics.

Price filtering and ordering must use effective prices.

Ordering must be deterministic, with ID as a tie-breaker.

Invalid query parameters must return the documented 400 response.

## Pagination

Use page-number pagination with 12 results per page.

Return exactly:

- count
- next
- previous
- results

Preserve active filters in next/previous links.

Do not paginate singleton cart or wishlist responses.

Test empty results, invalid pages, out-of-range pages and collections containing more than 12 records.

## Cart and wishlist

Preserve the original endpoints:

- GET `/cart/`
- POST `/cart/items/`
- PATCH `/cart/items/{id}/`
- DELETE `/cart/items/{id}/`
- GET `/wishlist/`
- POST `/wishlist/items/`
- DELETE `/wishlist/items/{id}/`

Implement using FastAPI routers, SQLAlchemy models and owner-scoped database queries.

Cart and wishlist must be real singleton objects for authenticated users.

Enforce database uniqueness.

Adding an existing cart item merges quantities.

Validate variant ownership, product availability and authoritative stock.

Adding an existing wishlist item must be idempotent.

Moving an item to cart must add it successfully before removing it from the wishlist.

## Reviews and addresses

Preserve all original endpoints:

- GET/POST `/reviews/`
- GET `/reviews/{id}/`
- PUT/PATCH/DELETE `/reviews/{id}/`
- GET/POST `/addresses/`
- GET/PUT/PATCH/DELETE `/addresses/{id}/`

Implement Pydantic validation and owner-scoped SQLAlchemy queries.

Enforce one review per user/product.

Recalculate review aggregates after create, update and delete.

Keep at most one default address per owner, using a database transaction.

Address changes must never modify historical order snapshots.

## Coupons and orders

Preserve the original endpoints:

- POST `/coupons/validate/`
- GET/POST `/orders/`
- GET `/orders/{id}/`
- PATCH `/orders/{id}/`
- POST `/orders/{id}/cancel/`
- POST `/orders/{id}/pay/`

Implement with FastAPI routers and service functions.

Enforce owner-scoped order access, staff-only management and valid order state transitions.

Coupon validation is advisory. Checkout must recalculate all amounts using server-side data.

## Checkout and transaction requirements

The checkout workflow must execute as one SQLAlchemy database transaction:

1. Retrieve authenticated user's cart.
2. Validate nonempty cart.
3. Validate active products and variants.
4. Validate stock.
5. Validate owned shipping address.
6. Validate coupon.
7. Calculate decimal prices server-side.
8. Create order.
9. Create immutable order items and shipping address snapshot.
10. Reduce the correct stock.
11. Create payment record.
12. Consume coupon redemption.
13. Clear cart.
14. Return the created order.

Any critical failure must roll back all related writes.

Implement owner-scoped idempotency using the UUID supplied by the frontend.

Same key and same canonical payload must return the original order.

Same key and different payload must return 409.

SQLite limitations around concurrent writes and row-level locking must be documented. Do not claim PostgreSQL-style row locking on SQLite.

CARD_SIMULATION and COD are the only supported payment methods. Never collect or store real card numbers.

## Media and image handling

The base contract accepts image URLs.

The frontend editor does not upload binary files.

Use an appropriate media-storage approach and return absolute HTTP(S) URLs.

Demonstrate development media upload through a FastAPI-compatible upload endpoint or a separate administrative workflow.

A versioned multipart API and polished upload UI are optional extensions, not hidden requirements for this frontend.

## Administrative operations

The original Django Admin requirement is removed.

Implement staff management through protected FastAPI endpoints.

For development, an optional administrative interface such as SQLAdmin may be added.

Staff-only operations must use backend authentication and authorization dependencies.

Coupon management can use protected staff endpoints or an optional administrative interface.

## Error handling

Preserve the original error format:

`{"detail":"Product is out of stock."}`

Field validation:

`{"quantity":["Requested quantity exceeds available stock."]}`

Nested errors must remain compatible with the frontend's error handling.

Use appropriate HTTP status codes:

- 200: successful reads, updates and actions.
- 201: successful creation.
- 204: successful deletion.
- 400: validation failure.
- 401: unauthenticated.
- 403: insufficient privileges.
- 404: missing or inaccessible resource.
- 405: unsupported method.
- 409: idempotency conflict.
- 429: throttling.
- 500: unexpected server failure.

Never expose stack traces, secrets, password hashes or internal database details.

## API implementation architecture

Use the following FastAPI architecture:

React → Axios/JWT → FastAPI routers → Dependencies → Pydantic schemas → Services → SQLAlchemy ORM → SQLite.

Responsibilities:

- **Routers:** Define HTTP endpoints and methods.
- **Dependencies:** Provide authentication, authorization and database sessions.
- **Pydantic schemas:** Validate requests and serialize responses.
- **Services:** Implement business rules and transactional operations.
- **Repositories/query layer:** Encapsulate database access where useful.
- **SQLAlchemy models:** Define entities, relationships and database constraints.
- **Alembic:** Manage database migrations.

Keep endpoint handlers thin and avoid placing complex business logic directly inside route functions.

## API audit map

The frontend API audit map remains unchanged:

- authApi → register, login, me, change-password.
- axiosClient → token refresh.
- profileApi → GET/PATCH profile.
- productsApi/categoriesApi/brandsApi → catalog APIs.
- resourceApi → catalog management and staff order management.
- reviewsApi → reviews.
- addressesApi → addresses.
- cartApi/wishlistApi → singleton and item operations.
- ordersApi → list/create/detail/cancel/pay.
- couponsApi → coupon validation.

All existing frontend services must continue to work against the FastAPI backend without changing the API contract.

## Definition of done

The backend is complete only when:

- All original endpoint paths and trailing slashes work.
- All request and response schemas match the contract.
- Authentication and JWT refresh work.
- Customer ownership and staff permissions are enforced.
- Catalog CRUD and filtering work.
- Pagination works correctly.
- Cart and wishlist operations work.
- Review and address ownership work.
- Checkout is transactional and idempotent.
- Order snapshots remain immutable.
- Stock and coupon usage are correct.
- Simulated payment and cancellation are idempotent.
- Tests cover successful and failed scenarios.
- React integrates with the real FastAPI backend.
- No fake application data or runtime mocks are used.
- Deployment, database limitations and security decisions are documented.

The original 45 acceptance scenarios remain mandatory and must be verified against the FastAPI implementation.

**This document defines the API contract. It does not prescribe a particular framework implementation beyond the FastAPI architecture documented above.**