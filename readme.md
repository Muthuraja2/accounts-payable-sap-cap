# Accounts Payable on SAP CAP

A Vendor Invoice Approval app built with SAP CAP (Node.js) and SAP Fiori Elements.

Supplier invoices are often approved over email, so nobody can easily see who approved what. This app puts the process in one place, with roles, rules and an audit trail.

> This is a portfolio demo. It runs locally with made-up data and is not deployed to SAP BTP.

## Features

- Create and edit invoices with line items, using drafts
- Totals and 5% VAT calculated on the server, in AED
- Approve, or reject with a reason
- Separation of duties between two roles
- Validation of dates, items, amounts and duplicate invoice numbers
- Automated tests for the key rules

## Roles

| Role | Demo user | Can do |
|---|---|---|
| AP Specialist | `specialist` | Create, edit and delete New invoices |
| AP Manager | `manager` | Approve and reject New invoices |

Demo users have no password and exist only in the development profile.

## Architecture

```mermaid
flowchart LR
  UI[Fiori Elements app] -->|OData V4| SVC[InvoiceService<br/>roles, rules, actions]
  SVC --> DB[(SQLite, local)]
```

| Folder | Content |
|---|---|
| `db/` | Data model and sample data |
| `srv/` | Service, authorization, constraints and handlers |
| `app/` | Fiori Elements app |
| `test/` | Automated and HTTP tests |
| `_i18n/` | Labels and messages |

## Run it

Requires Node.js and `@sap/cds-dk` 10.

```bash
git clone https://github.com/Muthuraja2/accounts-payable-sap-cap.git
cd accounts-payable-sap-cap
npm install
cds deploy
cds watch
```

Open http://localhost:4004/invoice-approval/webapp/index.html

Run the tests with `npm test`.

## Design decisions

| Decision | Reason |
|---|---|
| Side-by-side app in CAP | Keeps the S/4HANA core clean |
| Fiori Elements | Standard list and detail pattern with little UI code |
| Declarative constraints and roles | Less custom code, easy to review |
| Conditional update on approve and reject | An invoice can be decided only once |

## Next steps

- Read vendors from a released S/4HANA API
- Deploy to SAP BTP with HANA Cloud and XSUAA
- Invoice upload app (freestyle UI5)
- Posting to S/4HANA, email alerts and multi-level approval
