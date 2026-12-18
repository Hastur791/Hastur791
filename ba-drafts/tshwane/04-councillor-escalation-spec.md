# Requirements: Street Fault Log, councillor follow-up and escalation

**Status:** Draft for review (not yet in Confluence or Jira) · **Owner:** Project owner · **Last updated:** 18 Dec 2026 · **Jira epic:** TBC (proposed new epic under KAN)
**Source:** "Tshwane councillor conduct: escalation process" (project owner, 15 Dec 2026). Legal content in this spec comes from that document and has **not** been checked by a lawyer.

## 1. Background and problem
Street Fault Log tracks faults that residents log with the City, and will show when the City misses its service standard. When a fault stays unfixed, the next lever is the ward councillor. If the councillor does not follow it up, residents can escalate under the national Code of Conduct for Councillors (Schedule 7, Municipal Structures Act):

1. party structure;
2. Speaker of Council;
3. Gauteng MEC for CoGTA.

Today residents do this by hand, if at all. Each step needs a dated paper trail, the right contact, a properly built letter and an evidence pack. No law sets a deadline for a party or the Speaker to answer a resident, so the resident has to state proposed response times and track them.

This feature turns an unresolved fault, or any councillor-conduct concern, into a tracked **escalation case**. The app builds the letters and evidence pack from data it already holds (City references, dates, status history, photos). It tracks each step against proposed and statutory timeframes, and tells the resident when the next step is due.

## 2. Goals and success measures
| Goal | Measure | Target |
|---|---|---|
| Councillors are asked to follow up overdue faults | Overdue faults with a councillor follow-up request recorded | TBC (e.g. 50% in the first quarter after launch) |
| Escalations are well-founded | Escalation cases that reach the Speaker with a complete evidence pack (City reference, chronology, party trail) | 100% (the app blocks the Speaker step without them) |
| Residents know where they stand | Open cases with a next-step due date shown | 100% |
| Faults get fixed | Overdue faults fixed within 30 days of a councillor follow-up request | Baseline in first quarter, then TBC |

## 3. Users
| User | Needs |
|---|---|
| Resident (any signed-in user) | Ask the councillor to follow up their fault; open and run their own escalation case; know what to send, to whom, and when |
| Community organiser / ward group | Run one case on behalf of several residents, with their consent (FR-40, later) |
| Admin (project owner) | Keep the councillor and contact directory current; see all cases; help residents; act on abuse |
| Councillor, party, Speaker | Not users of the app. They receive letters that the resident sends |

## 4. Scope
**In scope:**
- councillor and contact directory;
- "ask your councillor to follow up" from a fault;
- escalation cases with a step tracker (steps 0 to 6 from the source document);
- proposed and statutory timeframes;
- letter generator;
- evidence list and evidence pack;
- overdue prompts;
- "Know your rights" section with the WhatsApp text;
- a new **Councillor complaints** tab that holds all of the above (section 5);
- case history.

**Out of scope (this release):**
- sending letters from the app (the resident sends by email or WhatsApp, as with the City portal today);
- complaints about City officials (different route);
- legal advice;
- publishing named councillor "scores" or league tables;
- criminal reports (the app points to SAPS and the Public Protector only);
- e-signatures and sworn affidavits.

## 5. Where it lives in the app
A new tab, **Councillor complaints**, after Statistics:

> Report · Issues · Statistics · **Councillor complaints** · Setup (admins)

On narrow phones the label may shorten to **Complaints** (TBC, test on a small phone). The tab holds:

| Section | Who sees it | Contents |
|---|---|---|
| Know your rights | Everyone, signed in or not | Councillor duties, the escalation route, City reporting channels, parallel routes, "Copy WhatsApp message" (FR-46) |
| My complaints | Signed-in residents | Their cases, each with its current step, next due date and overdue flag; **New complaint** button (FR-31, FR-48) |
| Complaint details | Case owner and admins | Step tracker, letters, evidence, history (FR-32 to FR-45) |
| All complaints | Admins | Every case by step and overdue status; hold, close, block (FR-49, section 10) |

Other screens link into the tab:
- A fault's details get an **Ask your councillor to follow up** button (FR-28).
- A fault's details get an **Open a councillor complaint** button, which starts a new case linked to that fault.
- The councillor and contact directory is edited in **Setup**, with the other admin settings (FR-24, FR-25).

## 5a. Process (to-be)
```mermaid
flowchart TD
  F[Fault logged with City<br/>reference number in app] --> O{Overdue or<br/>not fixed?}
  O -- no --> Done[Fixed: case not needed]
  O -- yes --> A[Ask councillor to follow up<br/>app builds message, resident sends, records date]
  A --> W{Councillor acted<br/>within 7 days?}
  W -- yes --> Done
  W -- no --> C[Open escalation case<br/>Step 0: evidence pack]
  X[Any other conduct concern] --> C
  C --> S1[Step 1 optional: notice to councillor<br/>proposed 7 days]
  S1 --> S2[Step 2: party Chief Whip, cc region<br/>proposed ack 5 working days, reply 21 days]
  S2 --> P{Proper reply<br/>within 30 days?}
  P -- yes, resolved --> Closed[Case closed with outcome]
  P -- no --> S3[Step 3: Speaker of Council<br/>party trail attached; ward: cc ward committee<br/>proposed ack 5 wd, decision 14 days]
  S3 --> D{Speaker decides<br/>to investigate?}
  D -- yes --> S4[Step 4: Rules and Ethics investigation<br/>proposed 60 to 90 days, updates every 30]
  S4 --> S5[Step 5: Council outcome<br/>statutory: Speaker informs MEC in 14 days]
  S5 --> Closed
  D -- no decision in 30 days / refused --> S6[Step 6: Gauteng MEC for CoGTA]
  S6 --> Closed
```
Parallel routes (SAPS, Public Protector) are shown as information at every step; the app does not track them.

## 6. Functional requirements
Priorities are MoSCoW. IDs continue the release 1 list.

### 6.1 Directory
| ID | Requirement | Priority | Notes |
|---|---|---|---|
| FR-24 | Admin keeps a directory of councillors: name, ward councillor or PR, ward (for ward councillors), party, official email and phone, source, "verified on" date, term start, active flag | Must | Council sworn in 26 Nov 2026. Councillors for Ward 79 and Ward 57: **TBC**; not in the ward boundary data |
| FR-25 | Admin keeps escalation contacts: party caucus Chief Whip and regional office per party; Office of the Speaker; Secretariat of Council; ward committee per ward; Gauteng MEC for CoGTA. Same fields: role, name, email, phone/address, source, verified on | Must | Source document lists several as "to be confirmed" |
| FR-26 | Contacts not verified in the last 6 months (TBC), or never verified, show a "check before sending" warning in every letter that uses them | Must | Contacts change after elections and reshuffles |
| FR-27 | The fault and case screens show the ward councillor for the fault's ward (from FR-20) | Should | |

### 6.2 Ask the councillor to follow up
| ID | Requirement | Priority | Notes |
|---|---|---|---|
| FR-28 | On a fault with at least one City reference that is not fixed, the reporter can open "Ask your councillor to follow up". The app builds a short message with: the fault, the City reference(s) and dates, days open, the service standard if known, and a request to escalate within 7 days (proposed). The reporter can edit the message, then copy it or share it to WhatsApp or email | Must | Same pattern as "Copy for municipal portal" |
| FR-29 | The reporter records the date sent and channel, and later "councillor replied" (date, short note) or "no reply" | Must | Added to the fault's history (FR-07) |
| FR-30 | The app suggests this step when a fault becomes Overdue (FR-09), and suggests opening an escalation case 7 days (proposed) after a follow-up request with no fix | Should | Depends on SLA targets (KAN-12 to KAN-14). Without targets, the reporter can still start manually |

### 6.3 Escalation cases
| ID | Requirement | Priority | Notes |
|---|---|---|---|
| FR-31 | Any signed-in resident can open an escalation case (decided 18 Dec 2026). It names the councillor (from the directory), links one or more faults (or none, for other conduct), selects the Schedule 7 duty or duties breached from a plain-language list, and states the outcome wanted (investigation, apology, corrective action, sanction) | Must | Schedule 7 list from the source document: good faith, quarterly report-back, attendance, interests and gifts, arrears, lawful conduct |
| FR-32 | The case shows the steps 0 to 6. For each step it records: date sent, sent to (contact), channel, proof of delivery noted, acknowledgement date and reference number, reply date, reply summary, and whether the reply dealt with the facts | Must | |
| FR-33 | For each step, the app works out **proposed** due dates from the date sent, and shows **statutory** timeframes separately and labelled as set by law. Proposed: councillor 7 days; party acknowledgement 5 working days and reply 21 days, escalate after 30; Speaker acknowledgement 5 working days, decision 14 days, updates every 30 days, finalise 60 to 90 days; MEC if no decision 30 days after acknowledgement or no progress after 90. Statutory: Speaker informs MEC 14 days after a finding; councillor appeal 14 days; Council response 14 days | Must | Working days exclude weekends and SA public holidays (list maintained by admin) |
| FR-34 | Overdue steps are flagged, and the case shows the next step that is now open (for example, "Party has not replied in 30 days: you can now write to the Speaker") | Must | |
| FR-35 | The Speaker step cannot be marked as sent until the case has: at least one City reference (for service faults) or a chronology entry, and the party step marked sent with its reply or proof of silence. The resident can override with a reason (for example, the councillor has no party) | Must | Keeps escalations well-founded |
| FR-36 | For ward councillors, the Speaker letter offers to copy the ward committee | Should | |
| FR-37 | If the Speaker refuses or is the subject of the complaint, the case offers Step 6 (Council special committee or MEC) directly | Should | Item 16(5) |
| FR-38 | Every change to a case is recorded with date and role, like the fault history (FR-07) | Must | |
| FR-39 | A case can be closed with an outcome (resolved, sanction, no action, withdrawn) and reopened | Must | |
| FR-40 | A case can be run by a group: the owner names the organisation and records each co-complainant's consent (name and date only) | Could | |
| FR-48 | Before opening their first case, the resident accepts short escalation terms: stick to facts and evidence; no insults or threats; the app gives general information, not legal advice; the resident is responsible for what they send. Acceptance is recorded with its date and the terms version | Must | Needed because any resident can open a case |
| FR-49 | An admin can put a case on hold or close it for abuse (with a reason the owner can see), and can stop a user opening new cases. Both actions go into the case history | Must | |
| FR-50 | A resident can have at most a set number of open cases at once (default 5, TBC); admins can raise it per user | Should | Limits vexatious use |

### 6.4 Letters and evidence
| ID | Requirement | Priority | Notes |
|---|---|---|---|
| FR-41 | The app generates the letter for steps 1, 2, 3 and 6 following the outline in the source document: subject line naming Schedule 7 and the councillor, who the resident is, facts in date order with evidence numbers, items breached, earlier steps and replies, request with the requested response time ("we request a response within…", never as a legal duty), the next step if there is no reply, and an annexure index | Must | Facts are pre-filled from linked faults: City references, dates, status history, councillor follow-up requests |
| FR-42 | The letter is editable before use, and can be copied, emailed (opens the resident's mail app) or printed / saved as PDF | Must | No sending from the app in this release |
| FR-43 | The resident keeps a numbered evidence list: linked faults, City references, uploaded files (screenshots, photos, letters, minutes), each with date and description | Must | Uploaded files are private (section 8) |
| FR-44 | The app produces one indexed evidence pack per step (printable / PDF): case summary, chronology, evidence index, and copies of earlier letters and replies | Should | Source document: "one indexed PDF per escalation step" |
| FR-45 | Every letter and pack ends with "General information, not legal advice" and the declaration that the information is true to the best of the resident's knowledge | Must | |

### 6.5 Information
| ID | Requirement | Priority | Notes |
|---|---|---|---|
| FR-46 | A public "Know your rights" section at the top of the Councillor complaints tab: councillor duties, the escalation route, City reporting channels, parallel routes (SAPS, Public Protector), and a "Copy WhatsApp message" button with the community text | Should | Contact numbers marked "check the City's website for changes"; admin-editable text with a "last reviewed" date |
| FR-47 | Public statistics show counts only: follow-up requests sent, cases by step reached and by outcome, per ward and quarter. No councillor names, no case details | Could | Avoids naming and shaming; see risks |

## 7. Non-functional requirements
| ID | Requirement | Priority |
|---|---|---|
| NFR-08 | Escalation cases, letters, evidence and follow-up replies are private: only the case owner (and co-owners) and admins can see them, enforced in the database (RLS) and in a private storage bucket | Must |
| NFR-09 | Legal content (duties, timeframes, contacts, letter wording) is held as data with a "last reviewed" date, not hard-coded, so it can be updated after an election or a by-law change | Must |
| NFR-10 | Party-neutral: no party is treated differently; the app never recommends a party or names councillors publicly | Must |
| NFR-11 | Letters and packs print cleanly on A4 from a phone or PC | Should |
| NFR-12 | The case history cannot be edited by the resident (same rule as the fault history) | Must |

## 8. Data and privacy (POPIA)
- **Complainant details** (name, address, contact details, ward) appear only in letters and packs that the resident generates. The app reuses the existing private contact table. They are never shown publicly or written to Jira or Confluence.
- **Councillor and official contacts** are public-office details and may be stored. Official channels only: never personal cell numbers unless published by the City or party.
- **Allegations of misconduct** about a named person are sensitive, and wrong ones could be defamatory. Cases stay private. Nothing about a case is published (FR-47 is counts only).
- **Third parties in evidence:** screenshots of WhatsApp groups and photos may show other residents. The app reminds the resident, on upload, to crop or blur other people's details. The source document says the same ("Do not share other people's personal details in groups").
- **Witness statements and co-complainants:** store names only with recorded consent. Signed statements stay offline in this release (TBC).
- **Retention:** TBC (open question 6 of release 1 applies). Proposed: keep closed cases for 2 years after closing, then delete evidence files and anonymise the case.
- **Deletion:** a resident can delete their own case and evidence at any time (links to KAN-26).

## 9. Integrations and notifications
| Integration | Method | Status |
|---|---|---|
| Councillor, party and Speaker | Manual: app builds the letter, resident sends by email / WhatsApp / post, records the date | New |
| Reminders when a step is due | Email (needs own email provider, NFR-04 / KAN-24) or in-app banner | New; in-app first |
| Ward data | Ward from the fault's location (FR-20) | Built |
| Councillor names per ward | Manual admin entry (no known feed) | New |

## 10. Reporting
- Admin view: all open cases, by step and overdue status.
- Definitions:
  - **Step overdue** = proposed due date passed with no acknowledgement or reply recorded.
  - **Resolved after follow-up** = fault fixed within 30 days of a councillor follow-up request.
- Public: counts only (FR-47).

## 11. Assumptions, constraints, dependencies
- Depends on: fault history (FR-07, KAN-9) and ward on each report (FR-20), both built; Overdue and SLA targets (FR-08, FR-09, KAN-12 to KAN-14) for automatic prompts; own email provider (KAN-24) for email reminders; privacy notice (KAN-25) updated to cover escalation data.
- Proposed timeframes are not law. The app must always word them as requests.
- The amended Tshwane Rules and Orders By-laws (adopted 26 Mar 2026, awaiting promulgation) may add timeframes. Data-driven timeframes (NFR-09) allow updating.
- The app is a single `index.html` (about 50 KB). The new tab sits in the same page, so it shares the navigation and sign-in. Its code goes in a separate file, `complaints.js`, loaded by `index.html`, so the main file stays manageable.

## 12. Risks
| Risk | Impact | Mitigation |
|---|---|---|
| Defamation or unfair allegations | Legal claim against the resident or the platform | Cases private; facts and evidence numbers in letters; "not legal advice"; no public naming; lawyer review of letter templates before launch |
| Stale contacts after elections | Letters go nowhere; SLA clock meaningless | "Verified on" dates and warnings (FR-26); review after each election |
| Misuse: harassment of councillors, vexatious cases (higher now that any resident can open a case) | Reputational harm; platform seen as partisan | Terms accepted before the first case (FR-48); admin hold, close and block (FR-49); open-case limit (FR-50); Speaker step needs evidence (FR-35); party-neutral design (NFR-10) |
| Third-party personal data in evidence | POPIA breach | Private storage, upload reminder, retention and deletion |
| Legal content out of date | Wrong advice to residents | Data-driven content with review dates (NFR-09); disclaimer |
| Feature makes `index.html` too big to maintain | Slower changes, more bugs | Tab code in its own file `complaints.js` |

## 13. Open questions
| # | Question | Owner | Needed by |
|---|---|---|---|
| 1 | ~~Who can open a case?~~ **Decided 18 Dec 2026: any signed-in resident.** Safeguards added: FR-48 to FR-50 | Project owner | Done |
| 2 | Names, parties and official contacts of the Ward 79 and Ward 57 councillors, the party Chief Whips, and confirmation that the Speaker's mailbox is active | Project owner | Before launch |
| 3 | Will a lawyer review the letter templates and the "Know your rights" text? | Project owner | Before launch |
| 4 | Public statistics: counts only (FR-47), or nothing public at all? | Project owner | Before build of FR-47 |
| 5 | Proposed timeframes: use the source document's values as defaults, editable per case? | Project owner | Before build |
| 6 | Retention period for closed cases and evidence | Project owner | Before launch |
| 7 | Should a councillor follow-up request require the fault to be Overdue first, or be available any time after the City reference? | Project owner | Before build |

## 14. Suggested build steps
Each phase can go live on its own. Estimates are rough story points (1 point ≈ half a day).

| Phase | What | Requirements | Depends on | Estimate |
|---|---|---|---|---|
| 0. Decisions | Answer open questions 3, 5 and 7 (question 1 is decided); collect councillor and party contacts for Wards 79 and 57 | — | — | Owner time |
| 1. Directory | `007_councillors.sql`: `councillors`, `escalation_contacts`, `schedule7_items` (plain-language duties), `public_holidays`; admin screens under Setup; councillor shown on faults | FR-24 to FR-27, NFR-09 | 004 (wards) | 5 |
| 2. Follow-up request | "Ask your councillor to follow up" on a fault; record sent / replied / no reply into the fault history | FR-28, FR-29 | Phase 1; 005 (history) | 3 |
| 3. Cases and tracker | `008_escalations.sql`: `escalation_cases`, `case_faults`, `case_steps`, `case_events`, RLS owner + admin; new **Councillor complaints** tab (code in `complaints.js`) with the Know your rights section, My complaints list, case screen, step tracker, proposed and statutory due dates (working days), overdue flags, Speaker-step check, close and reopen | FR-31 to FR-39, FR-48 to FR-50, NFR-08, NFR-10, NFR-12 | Phase 1 | 10 |
| 4. Letters and evidence | Letter generator for steps 1, 2, 3, 6 (pre-filled from linked faults); private storage bucket and numbered evidence list; print / PDF stylesheet; evidence pack per step | FR-41 to FR-45, NFR-11 | Phase 3 | 8 |
| 5. Prompts and info | Overdue-driven suggestions, in-app banners for due steps; full "Know your rights" content with WhatsApp copy button | FR-30, FR-34 banners, FR-46 | Phase 3; SLA targets (KAN-12 to KAN-14) for automatic prompts | 5 |
| 6. Later | Email reminders (after KAN-24); group cases with consent; public counts | FR-40, FR-47 | KAN-24; open questions 1 and 4 | 5 |

Total about 36 points for phases 1 to 5.

**Testing each phase:**
- Local PostgreSQL run of all database scripts, twice, with RLS checks:
  - one user cannot see another user's case;
  - a blocked user cannot open a case, and the open-case limit holds;
  - anon sees nothing;
  - only admins edit the directory.
- Browser test with fake data.
- Phone smoke test on the live project.

**Proposed Jira structure (to create after review):**
- One new epic, "Councillor follow-up and escalation".
- One story per phase (phases 1 to 5), split into stories at the FR level for phases 3 and 4.
- One task for phase 0 decisions.
- One task for the lawyer review.
