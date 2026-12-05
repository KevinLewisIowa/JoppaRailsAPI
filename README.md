# Joppa Rails API

This is the Rails/PostgreSQL API used by the Joppa Angular frontend. It stores routes, camps, client records, route sessions, interactions, reports, inventory, and administration data.

## Recommended setup

- Windows: use WSL2 with Ubuntu 22.04
- Ruby: 3.4.13 (the version pinned in `.ruby-version`)
- Rails: 8.1.4.1
- PostgreSQL: 14 or newer
- Node 18.10.0 for the Angular frontend, if running the full app locally
- Git
- Bundler: use the version compatible with the checkout and `Gemfile.lock`

Run Rails in WSL rather than from the Windows-side Ruby installation.

### Install dependencies in Ubuntu/WSL

```bash
sudo apt update
sudo apt install -y build-essential curl git libssl-dev libyaml-dev \
  libreadline-dev zlib1g-dev libpq-dev postgresql postgresql-contrib

# Recommended Ruby manager
git clone https://github.com/rbenv/rbenv.git ~/.rbenv
git clone https://github.com/rbenv/ruby-build.git ~/.rbenv/plugins/ruby-build
echo 'export PATH="$HOME/.rbenv/bin:$PATH"' >> ~/.bashrc
echo 'eval "$(rbenv init -)"' >> ~/.bashrc
source ~/.bashrc

rbenv install 3.4.13
rbenv global 3.4.13

gem install bundler
```

### Create the local databases

```bash
sudo service postgresql start
sudo -u postgres psql
```

In `psql`:

```sql
CREATE USER joppa WITH PASSWORD 'joppa';
ALTER USER joppa WITH SUPERUSER;
CREATE DATABASE workspace_development OWNER joppa;
CREATE DATABASE workspace_test OWNER joppa;
\q
```

The credentials above are for local development only. Do not copy them into production configuration.

### Install and initialize the app

```bash
cd /mnt/c/Users/wilso/source/repos/Joppa/JoppaRailsAPI
# Windows filesystem performance or Ruby native-extension issues may make a
# separate WSL checkout preferable; see docs/architecture.md.

bundle install
bin/rails db:setup
```

`db:setup` creates the schema and loads `db/seeds.rb`. The seed file contains local sample data and creates a test admin account. Read the seed output for a generated temporary password; do not reuse real credentials or contact data in local fixtures.

### Run locally

```bash
bin/rails server -b 0.0.0.0 -p 3000
```

The API is normally available at `http://localhost:3000`.

## Database configuration

The default environment is defined in `config/database.yml`:

| Rails environment | Database | Host/user |
|---|---|---|
| Development | `workspace_development` | `localhost` / `joppa` |
| Test | `workspace_test` | `localhost` / `joppa` |
| Production | `workspace_production` | `WORKSPACE_DATABASE_PASSWORD` |

Production database configuration must use environment/secret management. Heroku-style deployments commonly provide `DATABASE_URL`.

## Essential commands

```bash
bin/rails routes                # list API routes
bin/rails console               # inspect models and run safe debugging queries
bin/rails db:migrate            # apply migrations
bin/rails db:rollback           # rollback the latest migration
bin/rails test                  # run the Rails test suite
bin/rails test test/models      # run model tests
bin/rails test test/controllers # run controller tests
```

After changing a migration or model relationship, run the focused test for that area before the full suite.

## Authentication

The API supports two authentication systems:

- **Modern admin login:** `POST /admin_login` accepts `email` and `password`, and returns an `AdminToken`. Tokens expire after seven days and require no shared secret between users.
- **Legacy shared login:** `GET /attemptLogin?passWrd=...` remains for volunteer compatibility and returns a shared `PassToken`.

Send the token in `Authorization`:

```http
Authorization: Bearer <token>
```

For backward compatibility, a raw token is also accepted. `ApplicationController` rejects missing or invalid tokens and distinguishes expired tokens.

Some administrative actions call `authorize_admin!` or `authorize_super_admin!` explicitly. The shared token is legacy compatibility code, not a role model.

## API organization

- `config/routes.rb` contains both generated REST resources and many explicit reporting/search endpoints.
- `app/controllers/` contains endpoint logic. Controllers are often intentionally thin or intentionally report-oriented; some contain substantial SQL.
- `app/models/` contains Active Record relationships and validations.
- `db/migrate/` is the source of database evolution.
- `db/schema.rb` is generated output.
- `test/models/` and `test/controllers/` contain Rails tests (controller coverage is extensive).
- `docs/` contains operational and domain-specific documentation.

The main domain relationships are:

1. A `Route` contains ordered `LocationCamp` records.
2. A route run is represented by `RouteInstance`, with route and heat-route variants.
3. `Client` records belong to an optional current camp and optionally to a household.
4. `ClientInteraction` records attendance/service activity for a camp on a route run.
5. Heater, tank, hose, and camping-equipment interactions track loans and returns.
6. Requested items, goals, prayer needs, notes, pets, barriers, housing, and vital records are client-associated records.

Use [docs/architecture.md](docs/architecture.md) for the detailed architecture and request paths.

## Frontend integration

The Angular app defaults to `http://localhost:3000/` in development. Start both projects for full-stack work:

```bash
# Terminal 1
cd /mnt/c/Users/wilso/source/repos/Joppa/JoppaRailsAPI
bin/rails server -p 3000

# Terminal 2
cd C:\Users\wilso\source\repos\Joppa\JoppaTest
npm run devStart
```

The CORS initializer allows cross-origin development requests.

## Testing against remote environments

Do not run seed or destructive commands against test or production data unless the task explicitly authorizes it.

Before debugging a remote Heroku environment:

- Confirm the frontend environment URL.
- Confirm the Heroku app name.
- Do not add credentials to source files.
- Prefer read-only SQL/report checks first.
- Never deploy or migrate a production app as a routine development action.

## Deploy and migration checklist

1. Run the complete relevant Rails test set locally.
2. Confirm migrations are reversible and work against a copy of the schema.
3. Deploy to the test app first.
4. Run migrations only with authorization.
5. Verify login, route start/end, client service, and one reporting path.
6. Document the deployment and record the migration.

See [docs/admin-login-user-guide.md](docs/admin-login-user-guide.md) and [docs/vital-record-dashboard-auth-plan.md](docs/vital-record-dashboard-auth-plan.md) for feature-specific guidance.
