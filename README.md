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
