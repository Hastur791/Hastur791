# Requirements: Tshwane community reporting app, release 1

**Status:** Draft · **Owner:** Project owner · **Last updated:** 16 Dec 2026 · **Jira epics:** TSH (to be created)
**Confluence target:** space SD › 02 Requirements

## 1. Background and problem
Residents experience service-delivery problems (water leaks, power outages, potholes, missed refuse
collection, sewage spills, broken streetlights). Problems are reported to the City of Tshwane
individually, residents seldom hear back, and there is no shared record of how long the City takes
to fix things. Without data, the community cannot hold the City to its own service standards.

## 2. Goals and success measures
| Goal | Measure | Target |
|---|---|---|
| Make reporting easy | Median time to submit a report on a phone | Under 2 minutes |
| Make sure the City is told | Reports sent to the City within 1 hour of submission | 95% |
| Track to resolution | Reports with a final outcome (resolved / not resolved) | 80% within 60 days |
| Measure City performance | SLA adherence published per category per month | Monthly from month 2 |
| Adoption | Active reporters in the covered area | TBC |

## 3. Users
| User | Needs |
|---|---|
| Resident (reporter) | Report a problem quickly, get a reference, see progress, confirm the fix |
| Resident (viewer) | See what is already reported nearby; add "me too" instead of a duplicate |
| Administrator (project owner) | Check reports, record City references and status, manage categories and SLA targets |
| Community / ward committee | Statistics to escalate with the City and councillor |
| City of Tshwane | Receives clear, complete notifications (does not use the app) |

## 4. Scope
**In scope (R1):** mobile-first web app; report form; automatic notification to the City; status
tracking; reporter updates by email; admin back office; public map/list and SLA statistics page.

**Out of scope (R1):** native iOS/Android apps; integration with City systems (none known to be
available); SMS/WhatsApp notifications (candidate for R2); multiple languages (R2); payments.

## 5. Process (to-be)
```mermaid
flowchart LR
  A[Resident submits report] --> B[Reported]
  B -->|auto, after spam/duplicate check| C[Sent to City]
  C -->|admin records City reference| D[Logged with City]
  D --> E[In progress]
  D --> F[Resolved - unconfirmed]
  E --> F
  F -->|resident confirms| G[Resolved - confirmed]
  F -->|resident says not fixed| D
  D -->|past SLA target| H[Overdue - escalate]
  H --> E
  B -->|duplicate| I[Merged into existing report]
```
**SLA clock:** starts when the report is *Sent to City*, stops at *Resolved* (confirmed, or
unconfirmed after 7 days with no objection: TBC). Time from Reported to Sent to City is measured
separately as our own performance.

## 6. Functional requirements
| ID | Requirement | Priority | Notes |
|---|---|---|---|
| FR-01 | Resident can submit a report: category, location (map pin or address search), description, up to 3 photos | Must | Works without an account |
| FR-02 | Report captures GPS location from the phone with consent, editable on a map | Must | |
| FR-03 | Reporter may leave contact details (email, optional phone) to receive updates; clearly optional and private | Must | POPIA consent wording |
| FR-04 | Reporter receives a tracking number and a link to the report's status page | Must | |
| FR-05 | Before submitting, the app shows open reports nearby in the same category and offers "Me too" | Should | Reduces duplicates |
| FR-06 | On submission, the system emails the City the report details using the channel configured for the category | Must | Channels TBC |
| FR-07 | City notification includes category, location, description, photos, date reported, our tracking number; excludes reporter contact details unless the reporter consented | Must | |
| FR-08 | Admin can record the City reference number and change a report's status | Must | |
| FR-09 | Status change triggers an email to the reporter (if they left contact details) | Must | |
| FR-10 | Reporter (via private link) can confirm a fix or say it is not fixed; "not fixed" reopens the report | Must | |
| FR-11 | Reports past their category's SLA target are flagged Overdue and listed for escalation | Must | |
| FR-12 | Admin can send a follow-up / escalation email to the City from the report | Should | |
| FR-13 | Admin can mark reports as duplicate (merge), spam or invalid, with a reason | Must | |
| FR-14 | Admin can manage categories, City notification channels and SLA targets per category | Must | |
| FR-15 | Public page shows open and recent reports on a map and in a list, at street level, without personal data | Must | |
| FR-16 | Public statistics page: reports per category and month, median days to resolve, % resolved within SLA, open overdue count | Must | |
| FR-17 | Statistics can be filtered by category, ward and period, and exported to CSV | Should | |
| FR-18 | Monthly summary report generated for the community / ward committee | Could | |

## 7. Non-functional requirements
| ID | Requirement | Priority |
|---|---|---|
| NFR-01 | Mobile-first; usable on a low-end Android phone on 3G; pages under 1 MB | Must |
| NFR-02 | Photos compressed on the phone before upload | Must |
| NFR-03 | Spam protection on the report form (rate limit, CAPTCHA or similar) | Must |
| NFR-04 | WCAG 2.1 AA for public pages | Should |
| NFR-05 | Admin area protected by login with strong passwords or magic link; audit trail of status changes | Must |
| NFR-06 | Daily backups; data hosted with a reputable provider | Must |
| NFR-07 | Notification emails authenticated (SPF/DKIM) so they do not land in spam | Must |

## 8. Data and privacy (POPIA)
- Collect the minimum: contact details are optional and used only for updates about that report.
- Contact details are never shown publicly, never placed in Jira or Confluence, and are shared with
  the City only with explicit consent ticked per report.
- Photos: reporters are warned not to photograph people or car number plates; admin can blur or remove.
- Privacy notice and consent wording on the form; a way to ask for one's data to be deleted.
- Retention: contact details deleted X months after the report closes (TBC); anonymised report data
  kept for statistics.
- Responsible party and information officer named on the site (TBC).

## 9. Integrations and notifications
| Integration | Direction | Method | Notes |
|---|---|---|---|
| City of Tshwane | Out | Email per category | Addresses TBC; confirm the City accepts emailed reports and returns a reference |
| Reporter | Out | Email | Status changes, confirmation request |
| Maps | In | Map tiles and address search | e.g. OpenStreetMap |

## 10. Reporting
SLA adherence = reports resolved within the category's target ÷ reports resolved in the period.
Shown monthly per category and ward, with trend over time. Open reports past target shown separately
so slow, unresolved problems are not hidden.

## 11. Assumptions, constraints, dependencies
- The City accepts reports by email and issues reference numbers (to be confirmed).
- The City has published service standards per category (to be confirmed and sourced).
- One administrator at launch; volunteers may be added later.
- Proposed stack (decision pending): web app + Supabase (database, storage, auth) + transactional email service.

## 12. Risks
| Risk | Impact | Mitigation |
|---|---|---|
| City ignores emailed reports | No resolution, low trust | Admin follow-up, escalation list, ward councillor involvement |
| Resolution not confirmed | Inaccurate SLA statistics | Auto-confirm rule, admin verification, show "unconfirmed" separately |
| Spam or abusive content | Reputational, extra work | Rate limiting, moderation before public display |
| Personal data exposure | POPIA breach | Data minimisation, private fields, access control, review before launch |
| Low adoption | Thin statistics | Launch with ward WhatsApp groups and posters with QR code |

## 13. Open questions
| # | Question | Owner | Needed by |
|---|---|---|---|
| 1 | Which City email address / channel per category, and do they return a reference number? | Project owner | Before E2 build |
| 2 | City service-standard targets per category (with source) | Project owner / BA research | Before E5 build |
| 3 | Ward number(s) and boundary of the launch area | Project owner | Before launch |
| 4 | Should reports be visible publicly immediately or after admin approval? | Project owner | Before E1 build |
| 5 | Auto-confirm resolved after 7 days without objection: yes/no? | Project owner | Before E3 build |
| 6 | Domain name and who owns hosting accounts | Project owner | Before E6 |
| 7 | Retention period for contact details | Project owner | Before launch |
