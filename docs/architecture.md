# AURELIS architecture

## Tenancy
Organisations are tenant roots. A user may belong to multiple organisations through memberships. Every tenant-owned record carries an organisation identifier. Cross-tenant references must be constrained by composite foreign keys where applicable.

## Identity and authorisation
Supabase Auth authenticates users. Memberships define organisation membership and role. Never use user-editable auth metadata for authorisation. Initial membership RLS is a baseline, not the final permission matrix. Implement role- and resource-level checks before production.

## Money and valuation
Use PostgreSQL numeric types for monetary amounts. Preserve original currency, valuation date, basis, source and verification status. Store FX snapshots separately; never overwrite original amounts with converted values.

## Documents
Use private storage buckets. Signed downloads must verify organisation membership and document-level permissions. Never use public buckets for customer documents.

## AI
Retrieve only records the requesting user is authorised to access. Material factual answers must reference source record identifiers and dates. Do not allow arbitrary SQL execution or autonomous financial/legal decisions.

## Production gates
- MFA and secure session policies
- Resource-level authorisation matrix
- Server-controlled append-only audit writer
- Storage RLS and expiring signed URLs
- Rate limiting and abuse protection
- Backups and restore drills
- Adversarial tenant-isolation tests
- Independent security review
