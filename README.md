# AURELIS — Private Office Intelligence

AURELIS is a global, multi-tenant private-office operations platform for family offices, wealthy families and multi-company business owners.

## Current status

This repository contains the first application foundation: a responsive command-centre interface, Next.js project configuration, Supabase client bootstrap and an initial PostgreSQL schema with tenant-scoped Row Level Security. The dashboard is a non-connected preview and intentionally displays no fabricated financial figures.

## Stack
- Next.js App Router + TypeScript
- Supabase Auth + PostgreSQL + private Storage
- Tailwind-ready custom design system (CSS foundation included)
- Vercel deployment target

## Run locally
1. Install Node.js 20.9 or newer.
2. Run `npm install`.
3. Copy `.env.example` to `.env.local` and add a dedicated Supabase project's URL and publishable key.
4. Run `npm run dev`.
5. Visit http://localhost:3000.

The UI can be previewed without Supabase credentials; data operations are not yet wired up.

## Database setup
Apply `supabase/migrations/0001_aurelis_foundation.sql` only to a new, dedicated AURELIS Supabase project. Do not apply it to HealthOS, SyncSpace, ClientDesk or any other existing product database.

Before production use, extend the initial tenant-membership policies with permission-level checks. Implement secure organisation bootstrap and invitation flows through trusted server-side functions before onboarding real users. Never expose service-role credentials to the browser.

## Security and product principles
- No fabricated portfolio totals or AI-generated financial facts.
- Preserve original currencies and valuation dates.
- Store files in private buckets and authorise downloads per organisation and document permission.
- Enforce tenant and resource permissions on the server and in RLS.
- Keep audit records server-controlled and append-only.
- AI retrieval must use the same permission filters as the application.

## Roadmap
1. Auth, profiles, organisation creation and secure invitations.
2. Entities, ownership structures, assets, liabilities and dated valuations.
3. Private document vault, obligations and reminders.
4. Decision approvals, delegated tasks and audit event capture.
5. Permission-aware intelligence, reporting and AI assistant.
6. Independent security review, recovery tests and pilot onboarding.

AURELIS is not a bank, custodian, broker, accounting firm, law firm or tax adviser. It provides oversight and coordination software and must not imply regulated services it does not provide.
