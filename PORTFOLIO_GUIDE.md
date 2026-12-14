# Turn the capstone into credible interview evidence

The resume-worthy work is a complete, explainable system: database models, APIs, authentication, permissions, transactions, tests, deployment and frontend integration.

The provided React client gives you a demanding consumer for your FastAPI backend.

Clearly state that you implemented the backend and integrated a supplied frontend. If you also extend React, describe exactly what you changed.

## Minimum portfolio package

1. **Working demo:** A live deployment or repeatable local startup with catalog browsing, registration, variants, cart, address, coupon, checkout, payment simulation and order history. Show a staff change reflected in the storefront.

2. **Architecture diagram:** Include browser, frontend host, FastAPI application, API routers, dependency injection, service layer, SQLAlchemy ORM, SQLite database, media storage, trust boundaries and authentication lifecycle. Label simulated payments honestly.

3. **ER diagram:** Include cardinality, uniqueness, stock source, snapshot fields and ownership. Explain why order history cannot depend on mutable product records.

4. **Three short decision records:**
   - Custom User model and email authentication strategy.
   - Pydantic read/write schemas and nested relationship handling.
   - Transaction and idempotency strategy using SQLAlchemy.

   Include alternatives rejected and real tradeoffs.

5. **Evidence folder:** Include test report, permission matrix, query counts before/after optimization, responsive screenshots and a demo recording. Redact secrets and tokens.

6. **Runbook:** Include supported runtime versions, installation, environment variable names (never secret values), database migrations, sample data creation, staff creation, startup, health checks, deployment, backup/restore and rollback.

7. **Contribution statement:** Clearly distinguish supplied starter code from your implementation, extensions and collaborators. Link meaningful commits and PRs, not an invented narrative.

## 5–8 minute interview walkthrough

- **0:00–0:45:** Explain the user problem, technology stack and supplied frontend boundary.
- **0:45–2:00:** Browse/search/filter, select a variant, add it to the cart and show FastAPI requests.
- **2:00–3:15:** Select address, apply coupon, checkout and simulate payment. Show price and address snapshots.
- **3:15–4:15:** Demonstrate another user's order ID returning 404 and a customer attempting a staff-only write receiving 403.
- **4:15–5:30:** Explain the SQLAlchemy checkout transaction and idempotency implementation; demonstrate rollback and replay tests.
- **5:30–6:30:** Show a query optimization and its measurement method, including SQLAlchemy eager loading where appropriate.
- **6:30–8:00:** Show deployment and tests. Discuss one known limitation and your next improvement.

## Resume bullet templates — use only after completing the work

- "Built a FastAPI commerce backend and integrated it with a supplied React storefront, implementing REST APIs for catalog, cart, wishlist, reviews, addresses and orders using SQLAlchemy and Pydantic."
- "Implemented JWT authentication, role-based authorization and owner-scoped database queries; verified cross-user access protection with [actual number] automated negative tests."
- "Designed atomic, idempotent checkout with purchase-time snapshots, stock validation and coupon redemption using SQLAlchemy transactions; tested rollback and duplicate-request behavior."
- "Reduced catalog database queries from [measured before] to [measured after] using [actual technique], measured on [dataset and endpoint]."
- "Deployed [actual components] with [actual environment], documented Alembic migrations and recovery, and demonstrated responsive frontend/backend integration."

Do not fill brackets with estimates. Do not write "built the entire full-stack application from scratch" if you used this frontend unchanged.

Do not claim real payment integration, production users, revenue or scale. A strong honest project is more useful than inflated numbers.

## Questions you should be able to answer without reading code

### FastAPI architecture
- Why FastAPI routers? How did you organize endpoints?
- Why separate routers, schemas, services and repositories?
- What is dependency injection? How did you use `Depends()`?
- What is the difference between synchronous and asynchronous endpoints?
- When would you use `async def` versus `def`?

### Pydantic and validation
- Why separate read and write schemas?
- How did you prevent mass assignment and nested child-ID injection?
- What is the difference between Pydantic validation and database constraints?
- How do response models prevent accidental exposure of sensitive fields?

### Authentication and authorization
- How does JWT authentication work?
- How did you implement role-based authorization?
- Why is owner-scoped database filtering important?
- What is the difference between authentication and authorization?
- How can you prevent one customer from accessing another customer's resources?

### Database engineering
- Why SQLAlchemy 2.x?
- What is the difference between ORM models and Pydantic schemas?
- How do SQLAlchemy relationships work?
- Why use Alembic?
- How do you manage database sessions and transaction boundaries?

### Commerce and transactions
- How are variant stock and base product stock different?
- Can two buyers purchase the final unit?
- What does a database transaction guarantee?
- What does SQLite not guarantee for concurrent checkout?
- What happens if the order is saved but the network response is lost?
- How does your idempotency key work?
- What happens if a coupon's last redemption is used concurrently?
- What happens on cancellation?
- Why store order snapshots?
- What happens when an address or product is deleted?

### Performance and security
- How did you identify N+1 queries?
- How do `selectinload()` and `joinedload()` help?
- How do pagination and ordering affect correctness?
- How are decimals rounded?
- Why is cart total advisory?
- Why can frontend route protection never enforce backend security?
- Where are tokens stored, what can XSS do, and how would HttpOnly cookies change CSRF handling?
- What must change before this becomes a production store?

## Meaningful extensions after the base project

Pick one or two and own them end to end:

- Visual variant/image editors with uploads.
- Paginated searchable taxonomy selects.
- Inventory audit trail.
- PostgreSQL concurrent checkout tests.
- Measured query budgets.
- Accessible saved searches.
- Versioned checkout quotes.

Add API documentation, tests and a decision record for each.

A small feature with sound engineering is stronger than a long list of untested integrations.