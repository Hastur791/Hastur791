# Jira backlog draft: TSH, release 1

Project: **TSH** (Scrum) on tshwanereports11.atlassian.net · Labels: `r1` + area + MoSCoW
Traces to: SD › Requirements: Tshwane community reporting app, release 1

## Epics
| Key | Epic | Requirements |
|---|---|---|
| E1 | Resident reporting | FR-01–05, NFR-01–03 |
| E2 | City notification | FR-06, FR-07, FR-12, NFR-07 |
| E3 | Tracking and resident updates | FR-08–11 |
| E4 | Admin back office | FR-08, FR-13, FR-14, NFR-05 |
| E5 | Public map and SLA statistics | FR-15–18 |
| E6 | Platform, privacy and launch | NFR-04–06, section 8 |

## Stories and tasks
| # | Type | Epic | Summary | Priority | Pts | Traces |
|---|---|---|---|---|---|---|
| 1 | Task | E6 | Set up project, hosting, database and environments | Must | 3 | NFR-06 |
| 2 | Task | E6 | Design data model: reports, categories, statuses, history | Must | 3 | FR-01, FR-08 |
| 3 | Story | E1 | Submit a report with category, location and description | Must | 5 | FR-01 |
| 4 | Story | E1 | Pin location from phone GPS and adjust it on a map | Must | 3 | FR-02 |
| 5 | Story | E1 | Attach up to 3 photos, compressed on the phone | Must | 3 | FR-01, NFR-02 |
| 6 | Story | E1 | Optionally leave contact details with POPIA consent | Must | 2 | FR-03 |
| 7 | Story | E1 | Receive a tracking number and status link after submitting | Must | 2 | FR-04 |
| 8 | Story | E1 | See nearby open reports and add "Me too" | Should | 5 | FR-05 |
| 9 | Task | E1 | Add spam protection and rate limiting to the report form | Must | 2 | NFR-03 |
| 10 | Story | E2 | Email the City automatically when a report is submitted | Must | 5 | FR-06, FR-07 |
| 11 | Task | E2 | Configure authenticated email sending (SPF/DKIM) | Must | 2 | NFR-07 |
| 12 | Story | E2 | Send a follow-up / escalation email to the City from a report | Should | 3 | FR-12 |
| 13 | Story | E3 | Email the reporter when their report's status changes | Must | 3 | FR-09 |
| 14 | Story | E3 | Confirm a fix or reopen via the private report link | Must | 3 | FR-10 |
| 15 | Story | E3 | Flag reports that pass their SLA target as Overdue | Must | 3 | FR-11 |
| 16 | Story | E4 | Log in to the admin area securely | Must | 2 | NFR-05 |
| 17 | Story | E4 | Record the City reference and update a report's status | Must | 3 | FR-08 |
| 18 | Story | E4 | Mark a report as duplicate, spam or invalid with a reason | Must | 3 | FR-13 |
| 19 | Story | E4 | Manage categories, City channels and SLA targets | Must | 3 | FR-14 |
| 20 | Story | E5 | View open and recent reports on a public map and list | Must | 5 | FR-15 |
| 21 | Story | E5 | View SLA statistics by category and month | Must | 5 | FR-16 |
| 22 | Story | E5 | Filter statistics and export to CSV | Should | 3 | FR-17 |
| 23 | Story | E5 | Generate a monthly summary for the ward committee | Could | 3 | FR-18 |
| 24 | Task | E6 | Publish privacy notice, consent wording and data-deletion request | Must | 2 | Section 8 |
| 25 | Task | E6 | Accessibility and low-end phone test before launch | Should | 2 | NFR-01, NFR-04 |

**Totals:** Must 62 pts · Should 13 pts · Could 3 pts

## Example story in full (#10)
**Summary:** Email the City automatically when a report is submitted

**As a** resident, **I want** the City to be told about my report automatically **so that** I do not
have to log it separately and the clock on the City's service standard starts.

**Acceptance criteria**
1. Given a new report that passed the spam check, when it is saved, then an email is sent within
   5 minutes to the address configured for its category, and the status becomes "Sent to City".
2. Given the email is sent, then it contains category, location (address and map link), description,
   photos, date reported and our tracking number.
3. Given the reporter did not consent to sharing contact details, then the email contains no
   reporter name, email or phone number.
4. Given sending fails, when retried 3 times without success, then the report is flagged for the admin.
5. Given a category has no configured address, then the report stays "Reported" and the admin is alerted.

**Traces to:** FR-06, FR-07 · **Priority:** Must · **Points:** 5
**Blocked by:** open question 1 (City addresses)
