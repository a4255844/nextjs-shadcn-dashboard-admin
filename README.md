# Dashboard Next — Multi-tenant SaaS Admin

A production-grade SaaS dashboard starter built with **Next.js 16 App Router + Supabase + shadcn/ui**. Designed for teams that need real multi-tenant isolation, fine-grained RBAC, and i18n out of the box.

> 🚧 **Live demo**: *coming soon* (deploying to Vercel)

## Tech Stack

| Layer | Choice |
|---|---|
| Framework | Next.js 16 App Router (React 19, RSC + Server Actions) |
| Database | Supabase (Postgres) + Row Level Security |
| Auth | Supabase Auth (session cookies) |
| UI | shadcn/ui + Radix UI + Tailwind CSS 4 |
| Tables | TanStack Table 9 (URL-driven: filter / sort / paginate) |
| i18n | next-intl (5 locales: en / es / fr / zh / ar, full RTL for Arabic) |
| Charts | Recharts |
| Validation | Zod |
| Forms | React Hook Form + Sonner toast |

## What's Inside

### Multi-tenant Architecture

Each user belongs to one or more **organizations**. All business tables (`customers`, `orders`, `roles`, `permissions`) carry an `org_id`. Isolation is enforced at **two levels**:

1. **Database layer** — Every business table has an RLS policy that restricts rows to `org_id = current_user_active_org()`
2. **Application layer** — Server Actions and Route Handlers re-check permissions before mutating. Client-supplied `org_id` is **never trusted**; the active org is read from the server-side session.

### Fine-grained RBAC

Three-level permission model:

```
Role (e.g. Manager)
 └── Permission Keys (menu + button granularity)
      ├── customers.high_value.browse
      ├── customers.high_value.update
      ├── customers.at_risk.delete
      └── ...
 └── Member-level overrides (granted ↑ / denied ↓, deny wins)
```

Key features:

- **Segment-scoped permissions** — The three customer segments (All / High-Value / At-Risk) each have their own independent permission keys, not just one inherited key
- **Server Action scope validation** — `updateCustomer` / `removeCustomer` / export routes all validate against the correct segment-scoped key, not a parent-level fallback
- **Permission tree UI** — Expandable tree component where menu permissions and button permissions live side by side

### Core Modules

- **Dashboard** — Revenue chart + KPI cards
- **Customers** — Full CRUD across 3 segments, URL-driven filtering, CSV import/export with scope-aware permission checks, avatar upload
- **Orders** — Full CRUD, status workflow
- **Organization** — Member management, role management with real-time permission tree, invite flow with email link
- **Customizer** — Theme color palette + card style + dark mode + RTL toggle, persisted to localStorage, no flash on load

### i18n

5 languages with zero-config switching in the header. Arabic triggers full RTL via `dir="rtl"` on `<html>`.

## Database Overview

| Table | Purpose |
|---|---|
| `profiles` | 1:1 with `auth.users`, user display info |
| `organizations` | Each SaaS tenant |
| `org_members` | User ↔ org membership + role |
| `roles` / `permissions` / `role_permissions` | RBAC backbone |
| `member_permission_overrides` | Per-member grant/deny (deny wins) |
| `customers` / `orders` | Main business tables (org-scoped via RLS) |
| `org_invites` | Pending membership links |

17 migration files from `0001_profiles.sql` to `0017_customer_segment_permissions.sql`. All are idempotent and can be run in order.

## Getting Started

### 1. Prerequisites

- Node.js 20+
- A Supabase account (free tier is enough for local dev)

### 2. Setup

```bash
# install
npm install

# copy env template
cp .env.example .env.local
```

Then fill in `.env.local` with values from Supabase Dashboard → Project Settings → API:

```
NEXT_PUBLIC_SUPABASE_URL=https://<your-project-ref>.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=<your-anon-key>
```

### 3. Run Migrations

Open Supabase Dashboard → SQL Editor and run each file in `supabase/migrations/` **in order** (0001 → 0017). All migrations are idempotent (`IF NOT EXISTS`, `ON CONFLICT DO NOTHING`) so re-running is safe.

> Why not `supabase db push`? We don't commit `supabase/config.toml` yet. The dashboard SQL Editor approach works for everyone.

### 4. Seed

Migration `0011_seed_test_org.sql` creates a test org + some customers so you can sign up and see data immediately.

### 5. Run

```bash
npm run dev
```

Open `http://localhost:3000`, sign up, and you'll land in the dashboard.

## Deploy on Vercel

1. Push this repo to GitHub
2. Go to [vercel.com/new](https://vercel.com/new), import the repo
3. In **Environment Variables**, add:
   - `NEXT_PUBLIC_SUPABASE_URL` — your Supabase project URL
   - `NEXT_PUBLIC_SUPABASE_ANON_KEY` — your anon/public key
4. Click **Deploy** — Next.js build command and output directory are detected automatically

After first deploy, add the Vercel domain to Supabase → Authentication → URL Configuration → Additional Redirect URLs.

## Project Structure

```
app/
├── [locale]/(app)/           # protected routes (dashboard, customers, ...)
├── [locale]/(auth)/          # login, invite-consume
├── forbidden/page.tsx        # 403 route
├── api/export/customers/     # segment-scope aware CSV export
└── layout.tsx                # root locale-aware layout

src/
├── lib/                      # server-only utilities + API clients
│   ├── permissions.ts        # single source of truth: PERMISSION_KEYS + CUSTOMER_SCOPE_KEYS
│   ├── role-label.ts         # role → display name (i18n aware)
│   ├── route-guard.ts        # async requirePermission for RSC pages
│   ├── actions/              # Server Actions (zod + permission gate + DB)
│   ├── api/                  # thin Supabase query wrappers
│   └── supabase/             # SSR client factories + env helpers
├── components/
│   ├── orgs/                 # RolesPanel, PermissionTree, RoleFormDialog, MemberPermissionsDialog
│   ├── dashboards/customers/ # customers-table + CustomerFormDialog + scope filtering
│   ├── customizer/           # theme customizer Sheet + context
│   └── ui/                   # shadcn primitives
├── layouts/full/vertical/    # Sidebar + Header shell
└── i18n/                     # next-intl config + 5 locale JSON files

supabase/
├── migrations/               # 0001 – 0017 (run in order)
└── admin/                    # one-off maintenance scripts
```

## License

MIT — use it freely as a starting point for your own SaaS.
