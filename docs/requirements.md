# CLOUD-1042: Claims Portal development environment

**Status:** Intake in progress
**Requested by:** App team manager
**Target date:** January 15, 2027 (based on the request received December 24, 2026)
**Environment:** Development
**Users:** Approximately 50 internal testers

## Request

Provide an AWS development environment for a Java Claims Portal with a
PostgreSQL database and document uploads. The environment must be available by
the target date and must not contain real customer data.

## Requirements collected

The values below are examples supplied with the intake checklist, not approved
design inputs. The responsible teams must confirm or replace them before
implementation.

| Area | Information needed | Example only | Owner | Status |
| --- | --- | --- | --- | --- |
| Application | Runtime, listen port, health endpoint, CPU/memory | Java 21, 8080, `/health`, 1 GB | App | Pending confirmation |
| Database | Engine/version, allocated storage, backup retention | PostgreSQL, 20 GB, 1 day | Database | Pending confirmation |
| Network | VPC CIDR, connectivity to on-premises or other networks | `10.20.0.0/16`, none for dev | Network | Pending confirmation |
| Security | Encryption requirements, access model, data classification | Encrypt everything, no SSH, no real customer data | Security | Pending confirmation |
| Cloud platform | AWS account, region, naming convention, tags, state bucket | `us-east-1`, `claims-dev-*` | Cloud platform | Pending confirmation |
| Finance | Monthly budget, cost center, approver | `$120/month` | Finance / manager | Pending confirmation |
| Operations | Alert contacts and support hours | Team email, business hours | Operations | Pending confirmation |
| Documents | Allowed file types, maximum size, retention, access rules | Not provided | App / Security | Pending confirmation |
| Delivery | Deployment source, CI/CD identity, release process | Not provided | App / Cloud platform | Pending confirmation |

## Scope and delivery plan

| Stage | Work | Deliverable | Estimate |
| --- | --- | --- | --- |
| 1. Intake | Confirm the requirements and owners above | Completed ticket | 1–2 days |
| 2. Design | Plan subnets, firewall rules, service sizes, and cost | Diagram and short design document | 2–3 days |
| 3. Review | Review network and security design | Written approval | 1–3 days |
| 4. Setup | Establish repository, remote state, deploy role, and pipeline checks | Working setup and validation pipeline | 1 day |
| 5. Network | Create VPC, subnets, routes, NAT, and security groups | Pull request 1 | 1–2 days |
| 6. Data | Create IAM roles, document storage, RDS, and secrets | Pull request 2 | 1–2 days |
| 7. Compute | Create load balancer and Auto Scaling configuration | Pull request 3 | 1–2 days |
| 8. Monitoring | Configure alarms and VPC flow logs | Pull request 4 | 1 day |
| 9. Test | Run the approved acceptance criteria | Test evidence | 1 day |
| 10. Handover | Document outputs, demo, and operational handoff | README and ticket closure | 1 day |

Each infrastructure pull request follows: branch → Terraform change → plan →
teammate plan review → merge → apply → verification. Test and production are
later environments, using the same code with separate values, an approved
change request, and a deployment window.

## Acceptance criteria

- The app is reachable by the approximately 50 internal testers through the
  approved access path and passes its confirmed health check.
- Application, database, and document storage sizes and access controls match
  the approved design.
- Encryption, no-SSH access, and the prohibition on real customer data are
  verified.
- Backups, alarms, flow logs, alert routing, and support expectations match
  decisions recorded by the owning teams.
- Cost is reviewed against the approved monthly budget and cost center.
- Terraform plans are reviewed before apply; test evidence, outputs, and
  operational instructions are handed over.
- Temporary application infrastructure can be destroyed after testing without
  deleting the Terraform state bucket or bootstrap state.

## Questions blocking design approval

1. What AWS account and region should host dev, and who approves changes there?
2. Are the example runtime, port, health check, memory, PostgreSQL version,
   storage size, and backup retention correct?
3. What VPC CIDR is available, and is any private or on-premises connectivity
   required?
4. How will the 50 testers authenticate and reach the application?
5. Which document formats and maximum upload size are needed? What are the
   retention, deletion, and download authorization rules?
6. What encryption key requirements apply to S3, RDS, secrets, and Terraform
   state? Is a customer-managed KMS key required?
7. What are the approved resource naming and tagging standards, unique state
   bucket name, and state key?
8. What monthly budget, cost center, and approver should be recorded?
9. Which alert email/contact and support hours should be configured?
10. Should GitHub Actions deploy from this repository? If so, confirm the GitHub
    owner, repository, allowed branch/environment, and workflow approval model.

## Cost and lifecycle notes

The `$120/month` amount is an unconfirmed example, not a cost estimate or
approval. NAT gateways, load balancers, RDS, storage, and data transfer can
incur charges while running. Estimate costs after sizing and region are
confirmed. Destroy temporary application resources after each test session;
keep the remote state bucket and bootstrap resources so state remains
recoverable.
