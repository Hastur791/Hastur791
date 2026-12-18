# Project: Tshwane Service Delivery

- **Slug:** tshwane
- **Also known as:** Street Fault Log, Tshwane Reports
- **Type:** website / web app (mobile-first), with an admin back office
- **Status:** build (working prototype live)

## Atlassian
- **Site:** tshwanereports11.atlassian.net
- **Confluence space:** TSD ("Tshwane Service Delivery", space id 2064386). Requirements R1 page:
  https://tshwanereports11.atlassian.net/wiki/spaces/TSD/pages/2162689
- **Jira project:** KAN ("My Kanban Project", Kanban board, team-managed). Epics KAN-1 to KAN-6, release 1 backlog KAN-7 to KAN-27. Ward boundaries epic KAN-28 (KAN-29 to KAN-36; KAN-36 = future: saved wards per user).
- **Jira fields:** no story-points field; put the estimate in the description ("Estimate: N points"). Priority: Must = High, Should = Medium, Could = Low. Labels: r1, must/should/could, area.
- **Jira use:** ONLY for planning and tracking the development of the Tshwane app/website.
  Residents never log service-delivery issues in Jira; they report them in the app itself.
  Do not create Jira issues for individual potholes, leaks or outages.

## Purpose
Residents in the neighbourhood report service-delivery problems (water, electricity, roads,
refuse, sewage, streetlights, etc.) on the project's app. The app notifies the City of Tshwane,
tracks each report until it is resolved, and publishes statistics on how well the City meets its
service standards (SLA adherence) over time.

## Current app (as of 18 Dec 2026)
- **Name:** Street Fault Log · **Live:** https://hastur791.github.io/Hastur791/municipal-reporter/
- **Code:** repo hastur791/Hastur791, folder `municipal-reporter/`. Latest code: branch `claude/festive-tesla-u4bfnq` (includes the ward change from `claude/vigilant-newton-vr4oiz` and KAN-9). Database scripts in the repo: schema, 002–006 (004 = wards, 005 = status history, 006 = open Ward 57; 004–006 not yet run in the live Supabase project, see KAN-34)
- **Stack:** single `index.html` (Leaflet + OpenStreetMap, Nominatim address search), Supabase
  (database, sign-in, photo storage), GitHub Pages hosting. Database changes are numbered SQL files
  in `municipal-reporter/supabase/` run by hand in the Supabase SQL Editor.
- **Launch area:** Ward 79 (official City of Tshwane ward boundary). The old hand-drawn "Lyttelton Manor, Centurion" area is retired. Portal suburb line "LYTTELTON MANOR X01 - NA - WARD 79". The western half of Lyttelton Manor is in Ward 57; decided 18 Dec 2026 to open Ward 57 too (KAN-35). The app opens on Ward 79. Portal suburb text for Ward 57 still to confirm.
- **How the City is told today:** the reporter copies the report ("Copy for municipal portal") and
  logs it on the City's portal themselves, then adds the City's reference number in the app.
- Before writing requirements or stories, read the current code so they describe changes to what
  exists, not a new build.

## Stakeholders
| Role | Interest | Notes |
|---|---|---|
| Project owner | Runs the platform, sets priorities | The user |
| Resident (reporter) | Report a problem, see progress | Public; may be anonymous to the public |
| Community / ward committee | Statistics, escalation | |
| City of Tshwane | Receives notifications | Not a user of the app |

## Glossary
| Term | Meaning |
|---|---|
| Report | One service-delivery problem logged by a resident in the app |
| City reference | The reference number the City of Tshwane issues for a logged fault |
| Service standard / SLA | The City's target time to resolve a category of problem |
| SLA adherence | % of reports resolved within the service standard for their category |
| Confirmed resolved | The reporter or another resident has confirmed the fix |
| Ward code | The 8-digit Municipal Demarcation Board code for a ward (Ward 79 = 79900079) |
| Open ward | A ward where residents can log reports; admins open and close wards in Setup |

## Project rules
- POPIA applies strictly: reporter contact details are private and are never shown publicly,
  written to Confluence or Jira, or sent to the City without the reporter's consent.
- SLA targets come from the City's published service standards. Never invent them: mark TBC.
- Public statistics show locations at street or ward level, not house numbers.

## Open decisions
- Full category list matching the City portal's departments and query types
- City service-standard targets per category
- Keep manual portal logging, or add an automatic channel (email) as well
- Domain name for the app
- City portal suburb text for Ward 57 (Ward 57 itself is open, decided 18 Dec 2026)
- Which wards to open next, and when
