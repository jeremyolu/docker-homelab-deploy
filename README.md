# HomeLab Docker Setup

A local CI/CD homelab environment using Docker Compose, Jenkins, and Octopus Deploy. Built to simulate a real deployment pipeline across multiple environments.

---

## Architecture

The setup is split across three Docker Compose files:

### Base (`docker-compose.base.yml`)
Always-on infrastructure stack. All other environments depend on this being up.

| Service | Purpose |
| SQL Server 2022 | Shared database server for APIs and Octopus |
| RabbitMQ | Message broker for API services |
| Jenkins | CI server — polls GitHub for changes and triggers releases |
| Octopus Deploy | CD server — manages environments and runs deployment processes |

All base services share a named Docker network (`homelab`) which environment stacks join as external.

### Dev (`docker-compose.dev.yml`)
Runs sample API services in a development environment on the `homelab` network.

- `dotnetapi` → port `5000`
- `tapi` → port `3000`

### UAT (`docker-compose.uat.yml`)
Runs the same services in a UAT environment on the `homelab` network.

- `dotnetapi` → port `5001`

---

## Deployment Flow

1. **Jenkins** polls the GitHub repository for changes
2. On a new commit, Jenkins builds the project and calls the **Octopus CLI** to create a release and trigger a deployment
3. **Octopus** receives the deployment request, identifies the target environment, and executes the deployment process on the host machine
4. The deployment process runs the appropriate `docker compose` command to rebuild and restart only the target service — without affecting other running environments

```
GitHub → Jenkins (Poll SCM) → Octopus CLI → Octopus Deploy → docker compose (host)
```

---

## Environment Isolation

Dev and UAT run as separate Docker Compose projects using the `-p` flag:

```bash
docker compose -p homelab-dev -f docker-compose.dev.yml up -d
docker compose -p homelab-uat -f docker-compose.uat.yml up -d
```

This prevents Compose from treating them as the same project (which would cause containers from one environment to be affected by deployments targeting the other).

---

## Getting Started

### Prerequisites
- Docker Desktop
- A `.env` file for each environment

### Bring up the stack

```bash
# Start base infra first
docker compose -f docker-compose.base.yml up -d

# Start dev environment
docker compose -p homelab-dev -f docker-compose.dev.yml up -d

# Start UAT environment
docker compose -p homelab-uat -f docker-compose.uat.yml up -d
```

### Tear down

```bash
docker compose -p homelab-dev -f docker-compose.dev.yml down
docker compose -p homelab-uat -f docker-compose.uat.yml down
docker compose -f docker-compose.base.yml down
```

---

## Environment Variables

Secrets are managed via `.env` files and are not committed to version control.

```
MSSQL_SA=
MSSQL_SA_PASSWORD=
OCTOPUS_ADMIN_PASSWORD=
OCTOPUS_LICENSE=
OCTOPUS_MASTER_KEY=