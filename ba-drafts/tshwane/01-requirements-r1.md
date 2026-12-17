# Requirements: Street Fault Log, release 1 (current state and gaps)

**Status:** Draft · **Owner:** Project owner · **Last updated:** 16 Dec 2026 · **Jira epics:** KAN-1 to KAN-6 (project KAN)
**Confluence:** published 17 Dec 2026 to space TSD: https://tshwanereports11.atlassian.net/wiki/spaces/TSD/pages/2162689 (the Confluence page is now the master copy)
**App:** https://hastur791.github.io/Hastur791/municipal-reporter/ · code `municipal-reporter/` (branch `claude/bold-ritchie-7yv2my`)

## 1. Background and problem
Residents of Lyttelton Manor (Ward 79) report street faults to the City of Tshwane on the City's
portal, rarely hear back, and have no shared record of how long the City takes to fix things.
Street Fault Log gives the community one map of faults, tracks each one to a confirmed fix, and
will measure the City against its own service standards.

## 2. Goals and success measures
| Goal | Measure | Target |
|---|---|---|
| Make reporting easy | Median time to log an issue on a phone | Under 3 minutes |
| Make sure the City is told | Issues with a City reference within 2 days of logging | 90% |
| Track to resolution | Issues with a final outcome (confirmed fixed / closed) | 80% within 60 days |
| Measure City performance | SLA adherence published per category per quarter | From the next quarter after targets are loaded |

## 3. What the app does today
| Area | Built |
|---|---|
| Accounts | Sign up, sign in, password reset; admins via `admins` table |
| Reporting | Pick a point on the map or search an address; service-area mask; category and fault sub-type; portal fields (street, number, location, suburb/ward, intersection, pole number); description; photos; optional City reference |
| Privacy | Contact details stored in a separate private table (reporter + admins only); saved profile pre-fills them |
| City | "Copy for municipal portal" puts the report in the portal's field order on the clipboard; several City references per issue, with notes |
| Tracking | "Municipality closed it", "I confirm it's fixed" (reporter only), "Reopen issue" |
| Public view | Map, issue list with filters (open / closed / confirmed / category / mine), issue details and photos |
| Statistics | Totals (open / closed / confirmed), re-logged count, issues per quarter (municipal FY or calendar), per category |
| Setup (admins) | Issue types with portal department, query, sub-types, colour, pole-number flag; service areas drawn or imported from GeoJSON/KML |

## 4. Scope of release 1 (the gaps)
**In scope:** full category list; SLA targets and SLA statistics; status history; overdue list and
reminders; duplicate handling; moderation; POPIA notice; statistics filters and CSV export.
**Out of scope (R1):** native apps; automatic submission to the City portal (no known API);
SMS/WhatsApp; other languages.

## 5. Process (to-be)
```mermaid
flowchart LR
  A[Resident logs issue] --> B[Open - not yet with City]
  B -->|City reference added| C[Logged with City]
  C -->|past SLA target| D[Overdue]
  C --> E[Closed by City]
  D --> E
  E -->|reporter confirms| F[Confirmed fixed]
  E -->|reporter: not fixed| G[Reopened]
  F -->|fault returns| G
  G -->|new City reference| C
```
**SLA clock:** starts on the date of the first City reference; stops at "Closed by City" (or at
"Confirmed fixed" if the City never closes it). A reopened issue starts a new cycle; both cycles are
kept and the first one is used for SLA statistics (TBC).

## 6. Functional requirements
Status: ✅ built · 🟡 partly built · ⬜ not started

| ID | Requirement | Priority | Status | Notes |
|---|---|---|---|---|
| FR-01 | Log an issue with category, sub-type, map location, portal fields, description and photos | Must | ✅ | |
| FR-02 | Categories cover all common faults, matched exactly to the City portal's departments and query types | Must | 🟡 | 5 types today; see section 11 |
| FR-03 | Reporter's contact details are private and pre-filled from their profile | Must | ✅ | |
| FR-04 | Copy the report in portal format for logging with the City | Must | ✅ | |
| FR-05 | Record one or more City reference numbers per issue | Must | ✅ | |
| FR-06 | Prompt the reporter to add the City reference if none after 2 days | Should | ⬜ | Email or in-app banner |
| FR-07 | Every status change is recorded with date and who made it, and kept after reopening | Must | ⬜ | Reopen currently clears the closed/confirmed dates, so history is lost |
| FR-08 | Admin sets a service-standard target (days or hours) per category, with source | Must | ⬜ | Targets TBC |
| FR-09 | Issues past their target are shown as Overdue, with an overdue list for follow-up | Must | ⬜ | |
| FR-10 | Reporter is reminded to confirm or reopen after the City closes an issue | Should | ⬜ | |
| FR-11 | Before logging, show open issues of the same category nearby and offer "Me too" | Should | ⬜ | Counts affected residents without duplicates |
| FR-12 | Admin can mark an issue as duplicate (linked), invalid or spam, with a reason; hidden from statistics | Must | 🟡 | Admin can delete only |
| FR-13 | Statistics: % closed within target, median days to close, per category and quarter, trend | Must | ⬜ | |
| FR-14 | Statistics: open overdue count and oldest open issues | Must | ⬜ | |
| FR-15 | Statistics filtered by area/ward, category and period; export to CSV | Should | ⬜ | |
| FR-16 | Quarterly summary for the ward committee / councillor (PDF or printable page) | Could | ⬜ | |
| FR-17 | Email the reporter when someone else changes their issue's status | Could | ⬜ | Needs own email provider |

## 7. Non-functional requirements
| ID | Requirement | Priority | Status |
|---|---|---|---|
| NFR-01 | Usable on a low-end Android phone on mobile data | Must | 🟡 test needed |
| NFR-02 | Photos resized on the phone before upload | Must | ✅ (`shrink`) |
| NFR-03 | Access rules enforced in the database (Row Level Security) | Must | ✅ |
| NFR-04 | Own email provider connected so sign-up and reminder emails are not rate-limited | Must | ⬜ |
| NFR-05 | Deleting a user account must not delete their issues from statistics (anonymise instead) | Must | ⬜ reports cascade-delete with the user today |
| NFR-06 | WCAG 2.1 AA for public pages | Should | 🟡 |
| NFR-07 | Database changes kept as numbered SQL files, safe to re-run | Must | ✅ |

## 8. Data and privacy (POPIA)
- Built: contact details private; publishable key only in the page.
- Gaps: privacy notice and consent text on sign-up and on the report form; named responsible person;
  a way to request deletion; guidance not to photograph people or number plates (photos are public);
  retention period for contact details after an issue closes (TBC); account deletion anonymises
  rather than deletes reports (NFR-05).

## 9. Integrations
| Integration | Method | Status |
|---|---|---|
| City of Tshwane portal | Manual: copy text, reporter logs it, adds reference | ✅ |
| Maps and address search | OpenStreetMap / Nominatim | ✅ |
| Email (reminders) | Supabase + own SMTP provider, or a scheduled function | ⬜ |

## 10. Reporting definitions
- **Days to close** = City closed date − first City reference date.
- **SLA adherence** = issues closed within their category target ÷ issues closed, per quarter (municipal FY).
- **Overdue** = open with a City reference and older than the category target.
- Duplicates, invalid and spam are excluded. Open overdue issues are always shown next to adherence
  so slow, unresolved faults are not hidden.

## 11. Categories (to verify against the City portal)
Today: Pothole · Streetlight out · Streetlight working · Water leak · Damaged road sign.
Candidates to add (names and portal mapping TBC): No water / water outage · Burst pipe · Sewer
blockage or overflow · No electricity / power outage · Traffic lights not working · Stormwater drain
blocked · Refuse not collected · Illegal dumping · Grass cutting / overgrown verge · Cable theft or
exposed wires · Missing manhole cover.

## 12. Risks
| Risk | Impact | Mitigation |
|---|---|---|
| Reporters never add the City reference | No SLA clock | Reminder (FR-06); admin can add it |
| Reopen loses history | Wrong SLA statistics | Status history (FR-07) before building SLA stats |
| City "closes" without fixing | Inflated adherence | Show closed vs confirmed; count reopenings |
| Supabase built-in email limits | Sign-ups fail at launch | Connect own email provider (NFR-04) |
| Personal data in photos | POPIA breach | Guidance, admin removal |

## 13. Open questions
| # | Question | Owner |
|---|---|---|
| 1 | Final category list and exact portal department / query / sub-types | Project owner |
| 2 | City service-standard targets per category, and the source document | Project owner / BA research |
| 3 | Should SLA stats use the first cycle only, or every cycle after reopening? | Project owner |
| 4 | Should "Streetlight working" stay a category, or become a "fixed" status? | Project owner |
| 5 | Public immediately, or admin approval before an issue shows? | Project owner |
| 6 | Retention period for contact details | Project owner |
| 7 | Domain name | Project owner |
