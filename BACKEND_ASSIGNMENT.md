# PROJECT: Build the FastAPI backend for an existing e-commerce frontend

## Scenario

Your frontend team has delivered Form & Field, a React commerce application. It already sends HTTP requests to `http://localhost:8000/api/`.

Your job is to design, implement, test and explain the complete backend from an empty directory. You must satisfy the existing `API_CONTRACT.md` without modifying its contract to make the backend easier to implement.

**ALL MAIN CRUD APIs MUST BE IMPLEMENTED USING FASTAPI ROUTERS AND EXPLICIT ENDPOINT HANDLERS.**

Use SQLAlchemy 2.x models, Pydantic v2 schemas, dependency injection, service-layer business logic, authentication, authorization, filtering, searching, ordering and pagination.

Business actions belong in clearly defined endpoint handlers and service functions. Use HTTP methods and paths exactly as documented in the API contract. Explain method restrictions for singleton carts and transactional orders.

This is a substantial capstone. The supplied frontend is a starting asset, not evidence that you built a full-stack application yourself. You can credibly present the completed project as backend implementation and full-stack integration after implementing the backend, verifying every flow, documenting your decisions and distinguishing your contribution from the starter.

## Deliverables and definition of done

Submit a working repository, database migrations, repeatable student-authored sample data procedure, API tests, frontend integration evidence, an ER diagram, architectural decisions, deployment/runbook documentation and a 5–8 minute demo.

No genuine customer data or live payment credentials.

SQLite is the development database. Investigate PostgreSQL for production concurrency.

The backend directory deliberately contains no implementation.

Read the API contract first. The frontend already implements shopper and staff flows. A frontend build passing alone is not completion.

Acceptance means a real FastAPI server successfully serves registration, login/refresh, catalog, reviews, profile, addresses, cart, wishlist, checkout, orders, coupons and staff management.

## Architecture and domain responsibilities

React → centralized Axios/JWT layer → FastAPI routers → dependencies → Pydantic schemas → service layer → SQLAlchemy ORM → database.

Media URLs are returned by the backend; the client renders them.

The backend owns authorization, pricing, validation, totals, state transitions and stock.

Client buttons and disabled fields are usability features only.

## Domain model

Design these entities and explain their relationships before coding.

| Entity | Relationships and constraints |
|---|---|
| User | Unique normalized email, hashed password, staff privilege protected from public writes; choose user model strategy before migrations |
| UserProfile | One-to-one User; phone, date_of_birth, profile_image |
| Address | Foreign key User; one default per owner; order address snapshots remain independent |
| Category | Optional self-referencing foreign key parent; prevent cycles; unique slug |
| Brand | One-to-many Products; unique slug |
| Product | Foreign keys Category and optional Brand; decimal prices, SKU, availability, feature flags, timestamps |
| ProductImage | Foreign key Product; URL/file, alt text, primary flag, display order |
| ProductVariant | Foreign key Product; independently priced SKU and stock |
| Cart | One-to-one User; derived totals |
| CartItem | Foreign keys Cart/Product/optional Variant; unique product+variant within cart, positive quantity |
| Wishlist | One-to-one User |
| WishlistItem | Foreign keys Wishlist/Product; unique pair; teaches many-to-many through an association model |
| Order | Foreign key User; immutable address snapshot, order number, totals and states |
| OrderItem | Foreign key Order with purchase-time product name, SKU, variant name and price snapshots |
| Payment | Foreign key or one-to-one Order according to retry model; method, status, timestamps, no real card data |
| Coupon | Unique normalized code, fixed/percentage discount, minimum, cap, time window, usage limit, active flag |

You may add CouponRedemption/CheckoutAttempt records to enforce usage and idempotency, Inventory for stock movements, or product attributes for advanced variants.

Explain SQLAlchemy relationships, foreign keys, one-to-one and many-to-many associations, `ondelete` choices, indexes, unique constraints, check constraints, and why Pydantic validation alone cannot prevent concurrent duplicates.

## Progressive implementation phases

### 1 — FastAPI setup

Create a virtual environment and FastAPI project inside backend.

Use supported versions of Python, FastAPI, SQLAlchemy and Pydantic. Record exact dependencies.

Expected packages:

- fastapi
- uvicorn
- sqlalchemy
- pydantic
- pydantic-settings
- alembic
- python-multipart
- PyJWT
- pwdlib[argon2]
- pytest
- httpx

Optionally use `python-dotenv` and `email-validator`.

Configure application structure, settings, environment variables, API routers, database connection, migrations, logging and development media.

Do not commit secrets, virtual environments or databases.

React runs on `http://localhost:5173`; FastAPI runs on `http://localhost:8000`.

Configure CORS for the explicit frontend origin. Understand CORS is not authentication.

Document production CORS origins, allowed hosts, HTTPS and debug settings separately. Avoid unrestricted CORS as a deployment shortcut.

### 2 — Core models

Implement User, UserProfile, Category, Brand, Product, ProductImage and ProductVariant.

Use SQLAlchemy 2.x declarative models and relationships.

Configure useful database constraints and Alembic migrations.

Implement secure staff account creation through a controlled workflow.

Create your own realistic catalog with multiple categories, variants and images, enough records to exercise pagination.

Explain migration safety and media storage. Demonstrate uploading images through the API or an administrative interface.

No provided seed or backend solution exists.

### 3 — Pydantic schemas

Use Pydantic v2 request and response schemas.

Mark calculated and ownership fields as server-controlled. Credentials must never be returned in responses.

Practice:

- `BaseModel`
- `ConfigDict`
- `Field`
- `field_validator`
- `model_validator`
- `model_dump`
- `from_attributes`

Use separate ProductListSchema, ProductDetailSchema and ProductCreateUpdateSchema.

Read-side relationships are nested; write-side relationships use `*_id` keys.

Implement transactional nested image/variant writes without cross-product ID injection.

Explain why SQLAlchemy models and Pydantic schemas have different responsibilities.

### 4 — FastAPI routers and endpoints

Implement Category, Brand and Product routers with standard CRUD endpoints.

Use `APIRouter`, appropriate HTTP methods, response models, status codes and dependencies.

Keep endpoint handlers thin. Put business rules in service functions.

Implement database access through a clear repository or query layer where it improves maintainability.

Restrict unsupported operations.

Public reads show active resources only. Staff catalog requests with `include_inactive=true` include inactive data.

Never let a client grant itself staff status.

### 5 — API routing

Register routers using `app.include_router()`.

Match trailing slashes and IDs exactly.

Singleton and nested item routes must remain fixed:

- `/cart/`
- `/cart/items/`
- `/wishlist/items/`

Use explicit action endpoints for order cancel/pay and coupon validation.

Demonstrate route resolution. Do not redesign API contracts.

### 6 — Filtering, searching and ordering

Implement SQLAlchemy query filtering for:

- Category
- Brand
- Minimum/maximum effective price
- is_featured
- in_stock
- on_sale

Implement search across name, description, SKU, brand and category names.

Implement ordering with explicit allowed fields and rating/price annotations where needed.

Combine filters, preserve search during pagination, validate invalid ranges and booleans.

Implement administrative search and scope flags from the contract.

### 7 — Pagination

Configure page-number pagination with 12 records per page and the documented count/next/previous/results response structure.

Ensure deterministic ordering to prevent missing or duplicated records between pages.

Do not paginate cart or wishlist singleton responses.

Test empty datasets and invalid pages.

Category/brand selectors load successive API pages. Test a taxonomy larger than one page.

### 8 — Authentication

Implement:

- Email/password registration.
- Login.
- Access and refresh JWTs.
- Current-user endpoint.
- Change-password endpoint.
- Profile GET/PATCH.

Return the documented user/session structure, including `is_staff`.

Use secure password hashing and appropriate password validation.

Reject duplicate normalized emails and password mismatch.

Validate expired and invalid tokens.

Test single-flight frontend refresh and failed-refresh logout.

Logout currently clears browser tokens, not server revocation. Explain the XSS tradeoff of sessionStorage and propose a versioned HttpOnly cookie/CSRF design for deployment.

### 9 — Permissions and object ownership

Implement authentication dependencies, staff dependencies and reusable authorization checks.

Enforce both endpoint-level authorization and owner-filtered SQLAlchemy queries.

Object-level checks alone do not filter list results or automatically protect create operations.

| Actor | Allowed behavior |
|---|---|
| Anonymous | Active catalog/category/brand reads; public reviews |
| Customer | Own cart/wishlist/profile/addresses/orders; create reviews and edit/delete own reviews |
| Staff | Catalog/category/brand/inventory management; all-order scope and valid order transitions |

Using unrestricted order queries for normal customer requests is wrong.

Filter private resources by the authenticated user.

Validate ownership of submitted address IDs, item IDs and nested related IDs.

A different URL ID must not expose another customer's data.

Test list, retrieve, create, update and delete independently with two users.

`scope=all` and `include_inactive` are privileged operations, not trusted strings.

Frontend ProtectedRoute/AdminRoute behavior is UX only. Backend enforcement remains mandatory.

### 10 — Cart

Implement Cart and CartItem, singleton retrieval, adding, quantity replacement and deletion.

Merge repeated product/variant adds.

Enforce uniqueness and validate merged quantity against authoritative stock.

Quantity must be a positive integer. An inactive or unavailable item is rejected.

Cart totals derive from current prices.

Base stock and variant stock must not be decremented twice.

Cart does not reserve inventory.

### 11 — Wishlist

Implement the customer's own singleton and item operations with database uniqueness.

Adding a duplicate is idempotent.

Moving to cart consists of two HTTP mutations: cart succeeds before wishlist removal.

Handle unavailable products and variant selection.

Never expose another user's list.

### 12 — Reviews

Implement Review endpoints, product filtering, owner writes and public read representations.

Enforce one review per user/product.

Rating must be integer 1–5. Validate title/comment.

Update average_rating and review_count on edits and deletion.

Purchased-only review eligibility is optional. If added, document it in a versioned contract and UI.

### 13 — Addresses

Implement address CRUD with owner assignment and filtering.

Validate required fields, country code and appropriate phone/postal rules without assuming all countries share formats.

Keep at most one default transactionally.

A customer cannot submit another customer's address during checkout.

Deleting or editing addresses must not rewrite prior orders.

### 14 — Orders

Create Order, OrderItem and Payment models.

Historical names, SKUs, prices and shipping addresses must survive future catalog changes.

Customers list/retrieve only their own orders; staff uses `scope=all`.

Restrict staff PATCH to valid order status transitions.

No general order delete or replace API.

Order number is server-generated and unique.

### 15 — Checkout

Implement the following business operation. Do not copy client totals.

Authenticated user → retrieve cart → validate nonempty cart → validate active products and variants → validate stock → validate owned address → validate coupon → calculate decimal prices → create order → create immutable items/address snapshot → reduce stock → create payment → consume redemption → clear cart → return Order.

For correctness, all critical writes must execute inside one SQLAlchemy database transaction.

An exception rolls back order, items, stock, payments, coupon use and cart changes.

Base tax/shipping are zero. Real financial rules are outside this educational contract.

CARD_SIMULATION and COD are the only methods. Never accept real card numbers.

Implement idempotent checkout with the provided UUID and owner-scoped uniqueness.

Replayed successful requests return the original order, not another stock decrement.

Same key with a different payload returns 409.

Carefully consider concurrent requests. SQLite alone cannot demonstrate row-level locking.

### 16 — Coupons

Implement Coupon and a validation endpoint.

Validate active/date window/minimum/usage/cap and discount type/value.

Use server-computed cart totals. Cart total supplied by the browser is advisory.

Validation is a preview and does not reserve usage.

Checkout rechecks and consumes usage atomically.

Percentage discount must be greater than 0 and at most 100. Fixed discounts must be greater than 0. Cap discount at eligible subtotal.

Use timezone-aware datetimes.

Manage coupons through protected staff APIs or a suitable administrative interface.

### 17 — Advanced validation and state transitions

Reject:

- Zero/negative/fractional quantities.
- Negative prices/stock.
- Discount greater than or equal to regular price.
- Mismatched variants.
- Another user's related objects.
- Missing required variants.
- Invalid ratings.
- Duplicate email/SKU/slug.
- Expired/inactive/exhausted coupons.
- Insufficient order amount.
- Inactive/out-of-stock checkout.

Read-only fields cannot be injected.

Implement the contract's order transition graph.

Cannot cancel shipped/delivered orders.

Cancel once restores stock and coupon usage once. Repeated cancellation is harmless.

Simulated pay is idempotent. No duplicate Payment records or charging.

Staff cannot bypass the same business rules through PATCH.

Use database constraints as the final protection against race conditions, with safe user-facing errors.

### 18 — Testing

Write meaningful model, schema, permission, API, transaction and integration tests.

Use separate customers and staff.

Test happy paths and failure paths.

Test exact response types, money strings, pagination envelope and nested relationships.

Assert side effects such as stock, cart, coupon use and snapshots, not just HTTP status.

Use Pytest, HTTPX and FastAPI's TestClient where appropriate.

Run concurrency tests with PostgreSQL if claiming overselling prevention under load.

### 19 — Frontend integration and portfolio handoff

Run the supplied React app against your real backend.

Exercise every route and form.

Fix backend mismatches rather than replacing API calls with fixtures.

Inspect browser Network requests, errors, token refresh and pagination.

Deploy the completed system if desired.

Record environment setup, API base URL, migration procedure, media hosting, static SPA fallback and rollback approach.

Finish the portfolio guide deliverables and submit evidence.

## HTTP behavior to explain in interviews

GET reads without intentional business mutations (singleton initialization is documented).

POST creates resources or invokes actions.

PUT replaces writable representation.

PATCH partially updates.

DELETE removes resources only where permitted.

Expected responses:

- 200: Successful read/update/action.
- 201: Successful resource creation.
- 204: Successful deletion.
- 400: Validation error.
- 401: Unauthenticated.
- 403: Insufficient privilege.
- 404: Missing or hidden records.
- 409: Idempotency conflict.
- 429: Rate limit exceeded.

Understand why internal failures must not return 200.

Error handling must support detail and field/nested-field messages from API_CONTRACT.md.

CORS/network failure is distinct from HTTP validation.

Never send password hashes, token secrets or stack traces in error responses.

## Required acceptance scenarios

Record requests, expected/actual status, assertions and evidence. Automate most scenarios; manually verify UI presentation as well.

1. Register customer: 201 Session, password hashed, `is_staff=false`.
2. Duplicate email with different casing: 400; one account.
3. Weak/mismatched password: 400 field errors displayed.
4. Correct and incorrect login: 200 vs generic 401.
5. Expired access with valid refresh: refresh then original request succeeds.
6. Multiple simultaneous expired requests: one refresh; safe retries.
7. Expired refresh: login redirect; no infinite retry.
8. Anonymous catalog/product detail: 200; no inactive resources.
9. Search by name, SKU, brand and category: matching results only.
10. Combined category/brand/price/stock filters: AND semantics; sale filter works.
11. Sort effective price, rating and newest: correct stable order.
12. Paginate more than 12 products: no missing/duplicate items; filters retained.
13. Empty search/nonexistent detail: empty UI/404.
14. Add base product twice: merged positive quantity.
15. Select and add variant: exact variant price/stock used.
16. Missing/foreign variant ID: 400; cart unchanged.
17. Zero/negative/fractional/excess quantity: 400; useful field error.
18. Update/remove cart item: totals recompute; deletion 204.
19. Duplicate wishlist and move to cart: unique wishlist; remove only after add succeeds.
20. Create/update/default/delete address: owner only; exactly one default.
21. Access another user's private IDs: 404; list is also scoped.
22. Checkout with foreign address: 400/404; no order/stock change.
23. Empty/inactive/out-of-stock checkout: 400; all side effects absent.
24. Successful checkout: order snapshots, correct stock decrement, cart cleared, Payment created.
25. Forced mid-checkout database failure: transaction rollback across every write.
26. Repeat same checkout key: same order; no duplicate effects.
27. Same key, changed body: 409.
28. Concurrent last-item purchase: at most one succeeds; document database-specific proof.
29. Valid/expired/inactive/exhausted coupons: discount/cap/minimum enforced; validation does not consume.
30. Tampered client cart_total/prices/user: no authority over server calculations/ownership.
31. Pay simulated order twice: one payment effect; order CONFIRMED.
32. Cancel twice/cancel delivered order: one restock; delivered cancellation rejected.
33. Staff invalid state jump/unpaid confirmation: 400; no state change.
34. Customer attempts staff create/update/delete: 403 for each action.
35. Customer scope=all/include_inactive: 403; no leaked data.
36. Staff product/category/brand CRUD: nested response, protected deletion, inventory changes.
37. Replace images/variants with foreign child ID: 400; no cross-product mutation.
38. Review create/update/delete, rating 0/6: ownership and aggregates correct; invalid rating 400.
39. Edit another user's review: 404; unchanged.
40. Change profile/password: own fields only; old password and confirmation validated.
41. Edit product/address after purchase: order snapshots unchanged.
42. Backend stopped/slow response: clear unavailable/loading UI, never fake success.
43. Mobile 375px/tablet/desktop: usable navigation/forms and no unintended overflow.
44. Keyboard-only flow: labels, focus visibility, submit buttons, error announcements.
45. Simulated payment privacy: no real card inputs or secrets in logs.

## Optional advanced challenges

After the base acceptance criteria pass, investigate:

- PostgreSQL inventory locking and row-level locking.
- Isolation levels and retry/deadlock handling.
- Inventory ledgers.
- Database indexes and query plans.
- SQLAlchemy `selectinload()` and `joinedload()` for N+1 optimization.
- Aggregate annotations.
- Custom pagination.
- Throttling.
- Cache invalidation.
- Recommendations.
- Recently viewed products.
- Soft deletion.
- Audit trails.
- OpenAPI documentation.
- Background email/outbox patterns.
- Observability and structured logs.

Atomic checkout and basic idempotency are already required. Advanced work proves them under real concurrent load and handles operational recovery.

Compare SQLite vs PostgreSQL explicitly. Do not claim row locks from a database that does not provide them.

Explain costs and tradeoffs rather than adding tools for a longer technology list.

Do not implement real payment processing as a hidden extension of CARD_SIMULATION.

## Assessment rubric (100 points)

| Area | Points | Evidence |
|---|---:|---|
| Models, migrations and constraints | 15 | ERD, schema and design rationale |
| Routers, schemas and exact contracts | 20 | Resource/action coverage and contract tests |
| Authentication, permissions and ownership | 20 | Adversarial two-user tests; no leaks |
| Checkout, stock, coupon and order integrity | 20 | Rollback, idempotency and snapshot tests |
| Filtering, pagination and query efficiency | 10 | Combined filters, query counts and ordering |
| Frontend integration and accessibility | 5 | Working real-API demo across viewports |
| Test quality and reproducibility | 5 | Repeatable clean setup and green test suite |
| Documentation and interview explanation | 5 | Portfolio evidence and honest ownership |

Security leaks, fabricated API success, implementing CRUD without proper FastAPI routing and service separation, or changing frontend contracts to bypass requirements prevent completion regardless of score.

## Final submission checklist

- [ ] Virtual environment and reproducible backend dependency manifest created by student.
- [ ] FastAPI application structure, routers and settings established.
- [ ] SQLAlchemy and Pydantic configured.
- [ ] JWT authentication and explicit CORS origin configured.
- [ ] SQLite works locally; PostgreSQL tradeoffs explained.
- [ ] Custom user decision made before initial migrations.
- [ ] All required domain entities, constraints and relationships documented.
- [ ] Alembic migrations run successfully from an empty database.
- [ ] Staff/admin and realistic sample catalog procedure documented.
- [ ] Media uploads demonstrated and URLs render in React.
- [ ] Pydantic schemas protect read-only/write-only fields.
- [ ] Nested product/image/variant schemas and writes validated.
- [ ] Main CRUD uses FastAPI routers and explicit endpoint handlers.
- [ ] Exact paths and trailing slashes satisfy API_CONTRACT.md.
- [ ] Appropriate actions and HTTP method restrictions implemented.
- [ ] JWT register/login/me/refresh/change-password work.
- [ ] Profile GET/PATCH and staff flags secure.
- [ ] Public vs staff catalog scopes enforced.
- [ ] Combined filters/search/order/page work across all collections.
- [ ] Cart merge/update/delete/variant/stock validation pass.
- [ ] Wishlist uniqueness and owner permissions pass.
- [ ] Review CRUD/ownership/aggregates pass.
- [ ] Address CRUD/ownership/single default pass.
- [ ] Checkout calculates prices entirely server-side.
- [ ] Order and address snapshots are immutable.
- [ ] Atomic checkout rollback verified.
- [ ] Idempotent checkout and conflict cases verified.
- [ ] Stock decremented once; cart clears only after success.
- [ ] Coupon validation and usage rules verified.
- [ ] Simulated payment and cancellation are idempotent.
- [ ] Order state transitions apply equally to staff actions.
- [ ] Two-user ID tampering tested for every private resource.
- [ ] Customer cannot create/edit/delete administrative resources.
- [ ] Error/status conventions and field messages match contract.
- [ ] Tests assert side effects and data integrity, not only status.
- [ ] Query optimization measured; N+1 explanation prepared.
- [ ] React build and frontend unit tests pass.
- [ ] Real FastAPI/React end-to-end demo recorded.
- [ ] Mobile and keyboard flows checked.
- [ ] Deployment/runbook, ERD and decisions written.
- [ ] Resume statements distinguish starter from student work.
- [ ] All claims backed by test or demo evidence; no invented metrics.