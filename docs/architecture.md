# Joppa Rails API Architecture

## Runtime

- Rails 6.1 API application
- PostgreSQL through Active Record
- Puma application server
- Rack CORS middleware
- bcrypt-backed modern admin passwords
- Legacy shared `PassToken` compatibility

Start with `bin/rails server -p 3000` for local development.

## Request pipeline

Every controller except the explicitly skipped login endpoints inherits `ApplicationController`.

`ApplicationController`:

1. Reads `Authorization`.
2. Accepts `Bearer <token>` or a raw token.
3. Checks `AdminToken` first.
4. Rejects expired or inactive admin identities.
5. Falls back to legacy `PassToken.exists?(api_token:)`.
6. Returns `{ message, type }` with HTTP 401 for failures.

Do not add a public endpoint by removing authentication from `ApplicationController` unless the endpoint is deliberately designed to be public and reviewed. Login endpoints skip authentication in `skip_admin_auth?`.

## Routing style

`config/routes.rb` uses a hybrid:

- REST resources for standard CRUD models.
- Named GET endpoints for domain-specific queries and reports.
- Camel-case endpoint names retained for Angular compatibility.

Examples:

- `GET /getCampsForRoute`
- `GET /getPaginatedClients`
- `GET /getRouteSummaryInfoForRoute`
- `GET /seen_and_serviced_report`

When changing an endpoint, update the frontend service call and verify `bin/rails routes`.

## Main domain model

### Route and camp

`Route` has many `LocationCamp` records. A camp belongs to a route and contains coordinates, stop position, expected arrival, notes, and active/heat-route flags.

### Route instance

`RouteInstance` represents a run of a route. It stores leader/scribe details, route member count, heat-route mode, and start/end timestamps.

The frontend reuses an active route instance for less than one day and closes or replaces old instances after that threshold.

### Client

`Client` is the central person record. It validates uniqueness by first name, last name, middle name, and birth date and has relationships for interactions, likes/dislikes, goals, requests, pets, tents, notes, dwellings, friends, barriers, mailbox/rent details, and vital records.

Use filtered summary endpoints rather than loading every client association in broad listing screens.

### Interaction and service history

`ClientInteraction` records `was_seen`, `serviced`, and `still_lives_here` for a client/camp pair. Route summaries count interactions across the route instance time window.

Heater, tank, hose, and camping equipment use separate interaction tables to track loan assignment and return status.

## Common controller patterns

Most resources follow:

```text
index -> all records
show -> one record
create -> new ActiveRecord instance
update -> update and render
destroy -> delete
```

Named endpoints are common for:

- Paginated listings
- Search and filtering
- Report aggregations
- Client associations
- Route-instance calculations
- Heating/equipment checkout

Several report methods contain PostgreSQL-specific SQL, including joins, `array_agg`, `EXTRACT`, and subqueries. Keep migrations and tests PostgreSQL-aware.

## Database changes

Use Rails migrations:

```bash
bin/rails generate migration AddExampleToClients
bin/rails db:migrate
bin/rails db:migrate RAILS_ENV=test
```

Review `db/schema.rb` after migration. Never edit schema manually as a substitute for a migration.

## Tests

The test suite uses Rails Minitest, fixtures in `test/fixtures/`, model tests, and controller tests.

Run focused tests first:

```bash
bin/rails test test/models/client_test.rb
bin/rails test test/controllers/clients_controller_test.rb
```

For authentication changes, test:

- Missing token
- Invalid token
- Expired admin token
- Valid admin token
- Valid legacy token
- Admin-only endpoint
- Super-admin-only endpoint

## Sensitive data

Client records can contain identity, address, health, housing, and vital-record data. Follow least-privilege access and do not reproduce real client records in fixtures, logs, issues, or screenshots.

Review [vital-record-dashboard-auth-plan.md](vital-record-dashboard-auth-plan.md) before exposing new dashboard or reporting access.
