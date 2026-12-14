# Form & Field

*A considered storefront. A production-style FastAPI full-stack commerce capstone.*

This repository provides a complete React frontend and a contract-driven backend assignment. **The FastAPI backend is intentionally empty.** Students build it themselves, then demonstrate real end-to-end commerce flows.

There are no runtime mocks, seeded frontend products, fake accounts or local orders.

## Start the frontend

Use Node.js 20.19+ or 22 LTS and npm.

```sh
cd frontend
npm ci
cp .env.example .env
npm run dev
```

Open http://localhost:5173.

The frontend expects `http://localhost:8000/api`. Configure `VITE_API_BASE_URL` to change it; restart Vite after editing the environment.

Initially API requests fail because the backend has not yet been implemented. This is expected. Do not fix it with mocks.

```sh
npm run build
npm test
npm run preview
```

The production bundle is `frontend/dist`. An SPA host must rewrite application routes (e.g. `/orders/21`) to `index.html`. Build-time API configuration must point to the deployed API.

The Google-hosted fonts are optional visual enhancement; local fallback fonts preserve usability offline.

## What is included

- Responsive storefront with original Form & Field branding, a CSS editorial illustration, API-backed category/featured/new/popular/deal collections, product search, filters, ordering and pagination.
- Product galleries, variant selection, quantity/stock controls, wishlist, cart, review creation/editing/deletion.
- Registration/login, centralized JWT refresh, protected customer/staff routes, profile editing, password changes and address CRUD.
- Checkout with owned shipping address, coupon preview, COD/simulated card payment, retry idempotency key, order success/history/detail/cancellation/payment.
- Staff product/category/brand CRUD and order state management. Advanced nested product image/variant editing uses JSON arrays with documented fields.
- Central endpoint registry, reusable API services, query/mutation states, Context authentication/cart/wishlist, responsive styles and accessible forms.

## Architecture and repository

```text
frontend/
  src/
    api/          Endpoint registry, Axios/JWT and service layer
    components/   Layout, reusable states, forms, cards and route protection
    context/      Auth, cart and wishlist state
    hooks/        Request lifecycle hook
    pages/        Catalog, product, account, shopping, orders and staff UI
    utils/        Currency/date helpers
    App.jsx       Route table
    styles.css    Responsive visual system
  .env.example
  package.json
  package-lock.json

backend/
  app/
    api/          API routers and dependencies
    core/         Configuration, security and settings
    db/           Database connection and session management
    models/       SQLAlchemy database models
    schemas/      Pydantic request/response schemas
    services/     Business logic
    repositories/ Database access layer
    main.py       FastAPI application
  alembic/        Database migrations
  tests/          Backend tests
  .env.example
  requirements.txt
  alembic.ini

API_CONTRACT.md
BACKEND_ASSIGNMENT.md
PORTFOLIO_GUIDE.md
README.md
```

### Backend architecture

React → API services → Axios (JWT, refresh, errors) → FastAPI routers → Dependencies → Service layer → SQLAlchemy ORM → SQLite database.

- FastAPI routers handle HTTP endpoints.
- Pydantic schemas validate request and response data.
- Dependencies provide authentication, authorization and database sessions.
- Service layer implements business rules.
- SQLAlchemy handles database operations.
- Alembic manages database schema migrations.

API data is always authoritative. The client never calculates trusted order totals or authorizes backend operations.

Authentication tokens persist only in `sessionStorage` for this assignment. Document its XSS exposure and the HttpOnly cookie-based alternative before production use.

## Begin the assignment

1. Read `BACKEND_ASSIGNMENT.md` and understand the commerce domain.
2. Treat `API_CONTRACT.md` as the integration specification.
3. Create the FastAPI project inside `backend/`.
4. Configure SQLAlchemy, SQLite, Pydantic, environment variables and Alembic.
5. Start the FastAPI server on port 8000.
6. Implement API endpoints using FastAPI routers, Pydantic schemas, dependencies and service-layer logic.
7. Implement authentication, authorization, validation, database transactions and business rules.
8. Work through security, transaction, API and UI acceptance scenarios until the storefront works with real data.
9. Build a credible portfolio submission using `PORTFOLIO_GUIDE.md`.

## Core engineering requirements

- Use SQLAlchemy 2.x models and relationships.
- Use Pydantic schemas for request validation and response serialization.
- Keep route handlers thin; place business logic in services.
- Use dependency injection for database sessions and authorization.
- Implement JWT authentication and secure password hashing.
- Enforce owner-scoped access to customer resources.
- Use Alembic for version-controlled database migrations.
- Use database transactions for checkout, inventory and order operations.
- Implement idempotency for checkout requests.
- Add appropriate database constraints, indexes and validation.
- Test success cases, failure cases, permissions and database side effects.

The existing API contract must be preserved wherever possible so the React frontend continues to work without unnecessary changes. Any framework-driven changes must be documented and versioned.

## Scope and honest readiness

This is a production-style educational starter, not an already deployed production commerce platform.

Payment is simulated, tax/shipping are zero under the base contract, and there is no FastAPI implementation yet.

Frontend tests use isolated HTTP adapters only inside tests; they do not run in the app.

A successful Vite build proves the frontend compiles, not that the unbuilt backend works.

Before claiming a completed full-stack project:

- Implement the backend.
- Run backend tests and the real integration checklist.
- Verify authentication and authorization.
- Test real database persistence and transaction behavior.
- Deploy or document reproducible local operation.
- Record your own contributions.

Do not claim payment processing, production traffic, performance gains or security properties without evidence.

## Known extension points

- Staff nested data editing can become dedicated image/variant forms.
- Category/brand selectors load all pages and can gain async search for very large taxonomies.
- Refresh token revocation and HttpOnly cookie sessions need a documented authentication design.
- SQLite is the development database; database concurrency and deployment limitations must be documented before production.
- Payment gateway integration is outside the simulated payment scope.

None of these features is silently implemented in a fake backend.