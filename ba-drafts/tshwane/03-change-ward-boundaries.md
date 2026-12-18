# Change record: official ward boundaries and ward selection

**Project:** Tshwane Service Delivery (Street Fault Log) · **Type:** web app change (front end + database)
**Date:** 17 Dec 2026 · **Status:** Built and tested; not yet live · **Owner:** Project owner
**Code:** repo hastur791/Hastur791, folder `municipal-reporter/`, branch `claude/vigilant-newton-vr4oiz` (built on `claude/bold-ritchie-7yv2my`)
**Related requirements:** FR-01 (log an issue), FR-15 (statistics by area/ward), NFR-03 (rules enforced in the database), NFR-07 (numbered SQL files)

> For the business-analyst skill: this records a change that has already been built. Use it to
> (1) update the R1 requirements page in Confluence (space TSD), (2) add Jira stories for the work
> done and the follow-ups, and (3) update `projects/tshwane.md`. Show drafts before publishing.

> **Recorded 18 Dec 2026.** Jira: epic KAN-28 with KAN-29 to KAN-33 (built, In Review), KAN-34 (deploy
> 004 and 005, To Do), KAN-35 (Ward 57 decision, To Do); statistics by ward added to KAN-21 and KAN-22
> instead of a new ticket. Confluence requirements page updated (FR-18 to FR-22, FR-15, risks, open
> questions). `projects/tshwane.md` updated. The Confluence page is now the master copy.

## 1. Summary
Residents now choose their **ward** before logging a fault. The app shows the **official boundaries**
of all 107 City of Tshwane wards. Only wards the admin has opened can be chosen; for now that is
**Ward 79** only. The database works out each report's ward from its map position and refuses
reports outside an open ward.

## 2. Why
| Problem before | Result after |
|---|---|
| The service area was a hand-drawn box ("Lyttelton Manor, Centurion"), so its edges didn't match any official boundary | The area is Ward 79's official outline |
| Reports had no reliable ward, so statistics could never be split by ward (FR-15) | Every new report stores its ward code, set by the database |
| Growing to new areas meant drawing them by hand | An admin opens another ward from a list; no code change |

## 3. Data source
| Item | Detail |
|---|---|
| Boundaries | Official ward outlines for City of Tshwane (code TSH), all 107 wards |
| Original source | Municipal Demarcation Board / Electoral Commission of South Africa (IEC) |
| Obtained from | findmyward.co.za (`/wards/TSH.geojson`), on 17 Dec 2026 |
| Stored in the app | `municipal-reporter/wards/tshwane.geojson` (about 620 KB) |
| Ward ID | 8-digit Demarcation Board code, e.g. Ward 79 = `79900079` |
| Refresh | `python3 municipal-reporter/tools/update_wards.py` downloads the boundaries again |
| Terms | The site allows reference use and bans AI training (robots.txt). The app credits the original source in the file and in Setup |

The same site also publishes, per ward: councillor, population (Stats SA 2022), election history
and 2026 results, and 2026 candidates. **None of this has been added to the app.** It is listed in
section 10 as a possible follow-up.

## 4. What was built
### 4.1 Resident view (Report tab and map)
| Change | Detail |
|---|---|
| Ward list | New **Ward** drop-down at the top of the Report tab. It lists every ward: open wards under "Open for reports", the rest greyed out under "Not open for reports yet" |
| Default | The first open ward is chosen. The choice is remembered on that device |
| Suburbs | The suburbs in the chosen ward are listed under the drop-down (for Ward 79: Centurion SP4, Elarduspark, Irene Farm Villages, Kloofzicht, Lyttelton, Pierre van Ryneveld, Route 21 Business Park, Waterkloof Air Force Base) |
| Map | Chosen ward outlined in yellow. Other wards shown as faint dotted outlines; hover shows the ward name. Areas outside open wards stay greyed out |
| Clicking a closed ward | Message: "That spot is in Ward 57, which isn't open for reports yet." |
| Address search | Searches around the chosen ward; an address in a closed ward gets the same message |
| Report details | Issue details now show a **Ward** line |

### 4.2 Admin view (Setup tab)
| Change | Detail |
|---|---|
| Wards open for reports | Lists open wards, each with its portal suburb/ward text and a **Close for reports** button |
| Open another ward | Drop-down of all closed wards plus an **Open** button. The ward's official outline is copied into the database |
| Removed | The "draw an area by hand" and "import area from GeoJSON/KML file" tools. Boundaries now always come from the official file |
| Old areas | Any remaining hand-drawn area is flagged "not an official ward; reports can't be logged here; remove it" |
| Before the database update | Setup shows a prompt to run `004_wards.sql` |

### 4.3 Database (`municipal-reporter/supabase/004_wards.sql`)
| Change | Detail |
|---|---|
| `areas.ward_code`, `areas.ward_number` | New columns: which official ward an area is |
| `reports.ward_code` | New column with index: which ward a report is in |
| Ward 79 opened | Inserted with its official outline (175 points); keeps the portal line "LYTTELTON MANOR X01 - NA - WARD 79" |
| Old area retired | "Lyttelton Manor, Centurion" set to inactive (not deleted) |
| `ward_at(lat, lng)` | New function: returns the open ward containing a point (point-in-polygon, no PostGIS needed) |
| Trigger `reports_set_ward` | On every new report, and whenever a report is moved, the database sets the ward. If the spot is in no open ward it refuses: "That spot is not inside a ward that is open for reports". The ward can't be changed by hand |
| Existing reports | Tagged with their ward from their position. Reports outside every open ward keep a blank ward and are otherwise unchanged |
| Re-runnable | Safe to run more than once |

### 4.4 Other files
| File | Purpose |
|---|---|
| `municipal-reporter/tools/update_wards.py` | Refresh the boundary file; `--sql 79` prints SQL to open one ward |
| `municipal-reporter/README.md` | Setup step for `004_wards.sql`; new "Ward boundaries" section |

## 5. Requirement updates (proposed)
New IDs continue after FR-17. All are built except where marked.

| ID | Requirement | Priority | Status | Notes |
|---|---|---|---|---|
| FR-18 | The app shows official City of Tshwane ward boundaries | Must | ✅ | All 107 wards |
| FR-19 | Before logging, the resident chooses their ward; only wards open for reports can be chosen | Must | ✅ | Ward 79 only for now |
| FR-20 | The database sets each report's ward from its location and refuses reports outside open wards | Must | ✅ | Can't be faked from the browser |
| FR-21 | An admin opens or closes wards for reports from the official list | Must | ✅ | Replaces drawing/importing areas |
| FR-22 | Ward boundaries can be refreshed when the Demarcation Board changes them | Should | ✅ | Script; manual step |
| FR-15 | Statistics filtered by area/ward, category and period; CSV export | Should | 🟡 was ⬜ | Ward is now stored on reports; filter and export not built yet |

Update section 3 ("What the app does today"), Setup row, to: *Issue types …; wards opened or
closed from official Tshwane ward boundaries.* Reporting row: add *ward selection*.

## 6. Acceptance criteria (as tested)
| # | Given / When / Then | Result |
|---|---|---|
| AC-1 | Given Ward 79 is the only open ward, when the Report tab opens, then the Ward list shows 107 wards with only Ward 79 selectable, and Ward 79 is chosen | ✅ browser test |
| AC-2 | When the resident clicks a spot in Ward 57, then the message names Ward 57 as not open, and no report form opens | ✅ browser test |
| AC-3 | When the resident clicks a spot inside Ward 79, then the report form opens showing "Ward 79" | ✅ browser test |
| AC-4 | When a report is saved inside Ward 79, then its ward is stored as 79900079 | ✅ database test |
| AC-5 | When a report is sent for a spot outside open wards, then the database refuses it | ✅ database test |
| AC-6 | When someone tries to change a report's ward by hand, then it stays the same | ✅ database test |
| AC-7 | When `004_wards.sql` runs on a database with existing reports, then those inside Ward 79 are tagged, others stay blank, and running it again changes nothing | ✅ database test |

**How it was tested:** database scripts 001–004 run on a local PostgreSQL 16 copy with a stand-in
for Supabase's sign-in tables; app run in a headless browser with stand-in data. **Not yet tested
on the real Supabase project or on a phone.**

## 7. Deployment steps (not done yet)
| # | Step | Who | Status |
|---|---|---|---|
| 1 | Run `municipal-reporter/supabase/004_wards.sql` in Supabase SQL Editor | Project owner | ⬜ |
| 2 | Check: `select name, active, ward_code from public.areas;` shows Ward 79 active and the old area inactive | Project owner | ⬜ |
| 3 | Publish branch `claude/vigilant-newton-vr4oiz` (merge into the branch GitHub Pages serves, or point Pages at it) | Project owner | ⬜ |
| 4 | Smoke test on a phone: choose ward, log a test fault in Ward 79, try a spot outside | Project owner | ⬜ |

Order matters: if the new app goes live before step 1, it still works with the old area, and
Setup prompts the admin to run the script.

## 8. Finding: the old area crossed a ward boundary
By the official outline, the **western half of the old Lyttelton Manor box is in Ward 57**, not
Ward 79. The old map centre point (-25.836, 28.205) is also in Ward 57. The City portal's suburb
line still reads "LYTTELTON MANOR X01 - NA - WARD 79".

| Impact | Detail |
|---|---|
| Residents | With only Ward 79 open, faults in the western part of Lyttelton Manor can't be logged |
| Existing reports | Reports in that part stay on the map but have no ward |
| Portal text | The "Suburb / ward" text pre-filled for Ward 79 may be wrong for some streets |

Options: open Ward 57 as well (one click in Setup); or confirm with the City which ward those
streets fall in. **Decision (18 Dec 2026, project owner): open Ward 57 as well.** Built as `supabase/006_open_ward_57.sql`; the app still opens on Ward 79 (KAN-35, Done). Portal suburb text for Ward 57 still to confirm.

## 9. Risks
| Risk | Impact | Mitigation |
|---|---|---|
| Boundaries change after a redemarcation | Reports put in the wrong ward | Run the refresh script, then close and reopen affected wards (FR-22) |
| Boundary data from a third-party site | Site changes format or disappears | Copy is stored in the app; original source is the Demarcation Board / IEC |
| Portal suburb text doesn't match the official ward | City logs fault against the wrong ward | Decide section 8; review portal text per ward |
| Reports refused near a ward edge | Resident can't log a real fault | Open neighbouring wards as the service grows |

## 10. Open questions and follow-ups
| # | Item | Type | Owner |
|---|---|---|---|
| 1 | Ward 57: open it, or confirm the boundary with the City (section 8) | Decision | Project owner |
| 2 | Which wards to open next, and when | Decision | Project owner |
| 3 | Build FR-15: statistics and CSV export by ward | Story | Dev |
| 4 | Show ward facts (councillor, population) on the Report or Statistics tab? Councillor data must be refreshed after each election | Idea | Project owner |
| 5 | Should the "Suburb / ward" portal text be set per suburb rather than per ward? | Decision | Project owner |
| 6 | Deploy and smoke test (section 7) | Task | Project owner |

## 11. Suggested Jira items (project KAN)
Labels as per `references/jira.md`: r1, priority label, area.

| Summary | Type | Priority | Status | Traces to |
|---|---|---|---|---|
| Show official Tshwane ward boundaries on the map | Story | High | Done | FR-18 |
| Resident chooses ward before logging; only open wards selectable | Story | High | Done | FR-19 |
| Database sets report ward from location; refuse outside open wards | Story | High | Done | FR-20 |
| Admin opens/closes wards from official list (replace draw/import) | Story | High | Done | FR-21 |
| Script to refresh ward boundaries | Task | Medium | Done | FR-22 |
| Deploy ward change: run 004_wards.sql, publish branch, smoke test | Task | High | To do | FR-18–FR-21 |
| Decide Ward 57 handling for western Lyttelton Manor | Task | High | To do | FR-19 |
| Statistics and CSV export by ward | Story | Medium | To do | FR-15 |

## 12. Updates for `projects/tshwane.md`
- **Code:** latest branch is `claude/vigilant-newton-vr4oiz` (was `claude/bold-ritchie-7yv2my`).
- **Launch area:** Ward 79 (official boundary). Old hand-drawn "Lyttelton Manor, Centurion" area retired.
- **Database changes:** now include `004_wards.sql`.
- **Glossary:** add *Ward code*: the 8-digit Municipal Demarcation Board code for a ward (Ward 79 = 79900079). Add *Open ward*: a ward where residents can log reports.
- **Open decisions:** add Ward 57 handling and which wards to open next.
