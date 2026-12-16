# Project: Tshwane Service Delivery

- **Slug:** tshwane
- **Also known as:** Tshwane Reports, SD
- **Type:** website / web app (mobile-first), with an admin back office
- **Status:** discovery

## Atlassian
- **Site:** tshwanereports11.atlassian.net
- **Confluence space:** SD (exists)
- **Jira project:** TSH (to be created; Scrum board)
- **Jira use:** ONLY for planning and tracking the development of the Tshwane app/website.
  Residents never log service-delivery issues in Jira; they report them in the app itself.
  Do not create Jira issues for individual potholes, leaks or outages.

## Purpose
Residents in the neighbourhood report service-delivery problems (water, electricity, roads,
refuse, sewage, streetlights, etc.) on the project's app. The app notifies the City of Tshwane,
tracks each report until it is resolved, and publishes statistics on how well the City meets its
service standards (SLA adherence) over time.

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

## Project rules
- POPIA applies strictly: reporter contact details are private and are never shown publicly,
  written to Confluence or Jira, or sent to the City without the reporter's consent.
- SLA targets come from the City's published service standards. Never invent them: mark TBC.
- Public statistics show locations at street or ward level, not house numbers.

## Open decisions
- City of Tshwane notification channel(s) per category (email address, WhatsApp, e-Tshwane)
- City service-standard targets per category
- Hosting and tech stack (proposed: web front end + Supabase database)
- Ward number(s) and area covered at launch
- Domain name for the app
