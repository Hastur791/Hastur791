# Jira backlog draft: TSH, release 1 (remaining work)

**Created in Jira on 16 Dec 2026:** project **KAN** (Kanban) on tshwanereports11.atlassian.net. Epics E1–E6 = KAN-1 to KAN-6; rows #1–21 below = KAN-7 to KAN-27 in order.

Originally drafted for project TSH · Labels: `r1` + area + MoSCoW
Traces to: SD › Requirements: Street Fault Log, release 1. Built features are not ticketed.

## Epics
| Key | Epic | Requirements |
|---|---|---|
| E1 | Categories and portal mapping | FR-02 |
| E2 | Status history and data integrity | FR-07, FR-12, NFR-05 |
| E3 | Service standards and overdue tracking | FR-08, FR-09, FR-06, FR-10 |
| E4 | Duplicates and moderation | FR-11, FR-12 |
| E5 | SLA statistics | FR-13–16 |
| E6 | Privacy, email and launch readiness | Section 8, NFR-01, NFR-04, NFR-06 |

## Stories and tasks (suggested order)
| # | Type | Epic | Summary | Priority | Pts | Traces |
|---|---|---|---|---|---|---|
| 1 | Task | E1 | Confirm category list and portal department/query/sub-types | Must | 2 | FR-02 |
| 2 | Story | E1 | Load the full category list with portal mapping | Must | 2 | FR-02 |
| 3 | Story | E2 | Record every status change in a history table | Must | 5 | FR-07 |
| 4 | Story | E2 | Reopen keeps previous closed/confirmed dates in history | Must | 3 | FR-07 |
| 5 | Task | E2 | Keep issues when an account is deleted (anonymise reporter) | Must | 2 | NFR-05 |
| 6 | Task | E3 | Research City service standards per category, with source | Must | 3 | FR-08 |
| 7 | Story | E3 | Set a service-standard target per category in Setup | Must | 3 | FR-08 |
| 8 | Story | E3 | Show Overdue status and an overdue list | Must | 3 | FR-09 |
| 9 | Story | E3 | Remind the reporter to add the City reference | Should | 3 | FR-06 |
| 10 | Story | E3 | Remind the reporter to confirm or reopen after the City closes it | Should | 3 | FR-10 |
| 11 | Story | E4 | Mark an issue as duplicate, invalid or spam with a reason | Must | 3 | FR-12 |
| 12 | Story | E4 | See nearby open issues and add "Me too" before logging | Should | 5 | FR-11 |
| 13 | Story | E5 | Show % closed within target and median days to close per category and quarter | Must | 5 | FR-13 |
| 14 | Story | E5 | Show open overdue count and oldest open issues | Must | 2 | FR-14 |
| 15 | Story | E5 | Filter statistics by area, category and period | Should | 3 | FR-15 |
| 16 | Story | E5 | Export issues and statistics to CSV | Should | 2 | FR-15 |
| 17 | Story | E5 | Printable quarterly summary for the ward committee | Could | 3 | FR-16 |
| 18 | Task | E6 | Connect own email provider for sign-up and reminder emails | Must | 2 | NFR-04 |
| 19 | Story | E6 | Show privacy notice and consent on sign-up and report form | Must | 2 | Section 8 |
| 20 | Story | E6 | Request deletion of my account and contact details | Must | 3 | Section 8 |
| 21 | Task | E6 | Test on a low-end Android phone and fix accessibility issues | Should | 2 | NFR-01, NFR-06 |

**Totals:** Must 40 pts · Should 18 pts · Could 3 pts

Do #3–4 before #13: SLA statistics are only correct once reopen no longer erases dates.

## Example story in full (#3)
**Summary:** Record every status change in a history table

**As an** administrator, **I want** every status change kept with its date and who made it
**so that** SLA statistics stay correct when an issue is reopened.

**Acceptance criteria**
1. Given an issue, when anyone adds a City reference, marks it closed by the City, confirms it fixed
   or reopens it, then a history row is saved with the event, date, and user.
2. Given an issue is reopened, then its earlier closed and confirmed dates remain in the history.
3. Given any visitor opens an issue, then they see the history as a timeline, without names.
4. Given a reporter or visitor, then they cannot edit or delete history rows (admins only can).
5. Given existing issues, when the migration runs, then a history row is created from their current dates.
6. The change ships as `supabase/004_status_history.sql`, safe to re-run.

**Traces to:** FR-07 · **Priority:** Must · **Points:** 5
