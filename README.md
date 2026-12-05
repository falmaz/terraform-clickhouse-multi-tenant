# terraform-clickhouse-multi-tenant

Composable, cloud-agnostic Terraform modules for **multi-tenant ClickHouse** on ClickHouse Cloud and self-hosted clusters (including Altinity ClickHouse Operator).

Built on the two official ClickHouse Terraform providers:
- **[`ClickHouse/clickhouse`](https://registry.terraform.io/providers/ClickHouse/clickhouse/latest)** — ClickHouse Cloud control plane (services, replica scaling, idle suspension, IP allowlists).
- **[`ClickHouse/clickhousedbops`](https://registry.terraform.io/providers/ClickHouse/clickhousedbops/latest)** — ClickHouse SQL/RBAC data plane (databases, roles, users, settings profiles, fine-grained grants).

---

## Architecture

Control-plane and data-plane stacks are intentionally decoupled so provider endpoints are always known at plan time and core modules carry **zero AWS/GCP/Azure provider dependencies**:

```mermaid
flowchart LR
    subgraph ControlPlane["Stack 1: modules/service (ClickHouse/clickhouse)"]
        SVC["ClickHouse Cloud Service\n(idle-scaling + deletion protection\n+ 0.0.0.0/0 safety latch)"]
    end

    subgraph DataPlane["Stack 2: modules/tenant (ClickHouse/clickhousedbops)"]
        SVC -. "service outputs" .-> DB["Dedicated Tenant DB"]
        SVC -. "service outputs" .-> ROLE["Tenant Role"]
        PROF["Settings Profile\n(WRITABLE max ceilings or CONST)"] --> ROLE
        ROLE --> USER["Tenant User\n(SHA-256 hash)"]
    end

    subgraph CrossTenant["Stack 2: modules/grants"]
        GRANT["Table / Column Grants\n(e.g. BI or cross-tenant RO)"] --> ROLE
    end
```

## Modules

| Module | Path | Providers | What it provisions |
| :--- | :--- | :--- | :--- |
| **`service`** | [`modules/service`](./modules/service) | `ClickHouse/clickhouse` (`>= 3.44.0`) | ClickHouse Cloud service with replica sizing, idle scaling, deletion protection, `0.0.0.0/0` safety latch, base64 SHA-256 hash validation, and modern/legacy tier support. |
| **`tenant`** | [`modules/tenant`](./modules/tenant) | `ClickHouse/clickhousedbops`, `hashicorp/random` | Isolated tenant in one apply: dedicated database, role, noisy-neighbor settings profile (`max_memory_usage`, `max_execution_time`, `max_threads`, `max_result_rows`), canonical leaf database privileges, global privileges (`CREATE TEMPORARY TABLE`), and tenant user. |
| **`grants`** | [`modules/grants`](./modules/grants) | `ClickHouse/clickhousedbops` | Database-, table-, or column-scoped privileges for existing users or roles (BI service accounts, cross-tenant read-only sharing, CI/dbt users), with optional `ON CLUSTER` support and order-independent map keys. |

## Design Principles

1. **Noisy-neighbor protection by default:** Every tenant receives a `clickhousedbops_settings_profile` capping memory, execution time, threads, and result rows on its role. Defaults to `WRITABLE` with `max` ceilings so tenants can lower limits per query without ever exceeding their cap; set `guardrail_writability = "CONST"` to lock values strictly.
2. **Secure by default:**
   - `modules/service` enables `deletion_protection = true` and `idle_scaling = true`, blocks `0.0.0.0/0` unless `allow_public_access = true`, and validates that `password_hash` is base64-encoded SHA-256 (`base64sha256()`).
   - `modules/tenant` accepts a caller-supplied hex `password_sha256_hash` so plaintext credentials never enter Terraform state. If omitted, the module generates a password and exposes it as a sensitive `generated_password` output (note: generated passwords **are** stored in Terraform state; encrypt and restrict state access or pass `password_sha256_hash`).
3. **Cloud-agnostic core modules:** No AWS, GCP, or Azure provider is required by `modules/service`, `modules/tenant`, or `modules/grants`. Cloud integrations (such as AWS NAT Gateway EIP lookups or AWS Secrets Manager publishing) live in the caller's root stack—see [`examples/complete-multi-tenant`](./examples/complete-multi-tenant).
4. **Role-centric, canonical RBAC:** Privileges and resource limits attach to a tenant **role**, using canonical leaf ClickHouse privileges (separating global privileges like `CREATE TEMPORARY TABLE` from database-scoped privileges).
5. **Unit + real ClickHouse integration tests:** Every module includes native `terraform test` suites using `mock_provider` (Terraform >= 1.7), and CI runs an end-to-end apply/idempotency/SQL verification/destroy test against a live `clickhouse/clickhouse-server` container.

## Examples

- [`examples/complete-multi-tenant/01-service`](./examples/complete-multi-tenant/01-service) — Control-plane stack: resolves AWS NAT Gateway EIPs and provisions a ClickHouse Cloud service.
- [`examples/complete-multi-tenant/02-tenants`](./examples/complete-multi-tenant/02-tenants) — Data-plane stack: provisions two isolated tenants with distinct guardrails, publishes credentials to AWS Secrets Manager, and grants cross-tenant read-only table access.
- [`examples/self-hosted-rbac`](./examples/self-hosted-rbac) — Self-hosted ClickHouse multi-tenant RBAC (`ON CLUSTER` supported) with pre-hashed passwords, cross-database read grants, and zero cloud provider dependencies.

## Local Validation

```bash
make fmt-check
make validate
make test      # Requires Terraform >= 1.7 (mock_provider)
make lint      # Requires tflint
```

## License

[MIT](./LICENSE)
