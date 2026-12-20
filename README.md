# SpendLog

**Every expense. Every business. One platform.**

SpendLog is an independent, offline-first finance tracker for personal finances and multiple business workspaces. This repository currently contains the standalone browser prototype.

## Current prototype

- Personal, business, and combined workspace views
- Multiple business workspaces
- Income and expense records
- Loans, EMIs, credit cards, gold loans, chitty, and Pay Later balances
- Lent and borrowed money tracking
- Monthly cash-flow and management P&L snapshots
- Debt repayment ordering (snowball and avalanche)
- JSON backup and restore

## Run locally

1. Download or clone this repository.
2. Open `index.html` in a modern browser (Chrome recommended).
3. Start adding records in your chosen workspace.

No build step or package installation is required for this prototype.

## Important data and security notes

- The current prototype stores records in the browser's `localStorage` on the device and browser profile where it is used.
- It does **not** currently provide account login, cloud sync, server-side storage, multi-user access, or cross-device synchronization.
- Clearing browser site data can erase locally stored records. Use **Backup & Settings** to export JSON backups regularly and keep copies somewhere safe.
- Do not use this prototype as the only record of critical financial information.
- The P&L view is a basic management summary, not a statutory accounting, GST, or tax statement. Validate any compliance use with a qualified professional.

## Project status

This is an early standalone prototype. Planned production work includes automated tests, accessibility and security review, a reliable backend, authentication, encrypted cloud data, multi-device sync, and validated reporting.

## Repository layout

```text
spendlog/
├── index.html
├── README.md
└── .gitignore
```

## License

No open-source license has been added. All rights are reserved by the repository owner unless a separate license is added.

## Login and signup pages

The repository includes responsive `login.html` and `signup.html` front-end previews, linked from the main dashboard. They do not authenticate users or create accounts yet. The forms intentionally do not save or transmit credentials.

Before enabling real accounts, connect a trusted authentication provider and backend, configure secure sessions and access controls, and migrate financial records from browser-only storage to per-user cloud storage. Never store plaintext passwords or treat client-side form validation as authentication.

## Supabase authentication foundation

SpendLog now includes a Supabase browser-auth integration scaffold and an initial PostgreSQL schema:

- `login.html` and `signup.html` use Supabase Auth when configured.
- `supabase-config.example.js` is a template; copy it to `supabase-config.js` and add your project URL plus the browser-safe publishable/anon key.
- `supabase/schema.sql` creates profiles, personal/business workspaces, workspace memberships, and a generic financial-record envelope with Row Level Security (RLS).
- The schema grants access only to authenticated users and scopes records to workspace membership. Review and test policies before storing real financial data.

### One-time setup required

1. Create a Supabase project at https://supabase.com/dashboard.
2. In Project Settings → API, copy the Project URL and the **publishable** key (or legacy anon key). Never use a secret/service-role key in browser code.
3. In the repository root, create `supabase-config.js` by copying `supabase-config.example.js`; fill in the two values. Do not commit this real config file to a public repository.
4. In Supabase → SQL Editor, run the complete `supabase/schema.sql` file.
5. In Supabase → Authentication → URL Configuration, set the Site URL to your deployed SpendLog URL and add that URL plus `/login.html` to allowed redirect URLs.
6. Deploy the updated site and test email confirmation, login, logout/session persistence, and RLS isolation using two separate test accounts.

### Important current limitation

This is an authentication and database foundation, **not yet a complete cloud migration**. The existing dashboard still reads and writes its original browser-local data. It does not yet sync those records to Supabase, and signing in does not automatically transfer local records. Do not treat the app as production-ready or store sensitive financial records until the data layer is migrated, RLS tests pass, and backups are verified. Never publish `supabase-config.js` or any secret key.
