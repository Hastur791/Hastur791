# Confluence conventions

## Structure
One space per project (key in the project file). Standard page tree:
```
<Space home>
├── 01 Overview            (purpose, stakeholders, links to Jira board)
├── 02 Requirements        (one page per product or release: BRD)
├── 03 Solution design     (architecture, data model, integrations, wireframes)
├── 04 Decisions           (one page per decision: context, options, decision, date)
├── 05 Meeting notes       (one page per meeting, titled "YYYY-MM-DD <topic>")
├── 06 Status reports
└── 07 Reference           (glossary, contacts by role, external standards)
```
Create a missing parent page only when a page needs it, and say so in the draft.

## Page rules
- Title: short and specific ("Requirements: Resident reporting, release 1").
- First block: a status line: **Status:** Draft | In review | Approved, **Owner**, **Last updated**.
- Requirement IDs (FR-01, NFR-01) are stable: never renumber; mark removed ones "Withdrawn".
- Link every Jira epic from the requirement page and every epic back to the page.
- Labels: project slug, document type (requirements, decision, meeting-notes, status), release.
- Use Confluence tables and status macros where available; diagrams as Mermaid or described.

## Before publishing
Show the full draft, the target space and the parent page. Publish only after a yes.
Updating an existing page: show what changes, keep the rest of the page as it is.
