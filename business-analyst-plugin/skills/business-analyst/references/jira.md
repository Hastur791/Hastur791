# Jira conventions (Agile: Scrum or Kanban)

Jira tracks **development work** only. Check the project file for what Jira is and is not used for.

## Hierarchy
- **Epic**: a capability users would recognise ("Resident reporting"). Links to its requirements page.
- **Story**: one slice of user value, deliverable in one sprint. Written with `templates/user-story.md`.
- **Task**: technical or non-user work (set up hosting, configure email).
- **Sub-task**: steps inside a story or task, only when they help the person doing the work.
- **Bug**: a defect in something already built.

## Workflow (solution crafting to completion)
| Status | Meaning | Exit criteria |
|---|---|---|
| Backlog | Captured idea | Has a summary and an epic |
| Analysis | BA working on it | Problem and requirement IDs clear |
| Solution design | Approach being worked out | Design agreed, recorded in Confluence |
| Ready | Can be built | Meets Definition of Ready |
| In progress | Being built | |
| Review / Test | Being tested against acceptance criteria | All criteria pass |
| Done | Meets Definition of Done | |

If the board does not have these statuses, map to the closest ones and tell the user.

## Definition of Ready
Story format; acceptance criteria in Given/When/Then; traced to requirement IDs; estimated;
dependencies named; no open questions that block building.

## Definition of Done
Acceptance criteria pass; tested on mobile and desktop; no personal data in logs or test data;
Confluence updated if behaviour changed; deployed to production (or explicitly to staging).

## Fields
- Summary: verb first, under 80 characters ("Submit a report with photo and location").
- Labels: release (r1), area (frontend, backend, admin, notifications, stats), MoSCoW (must/should/could).
- Story points: Fibonacci 1, 2, 3, 5, 8. Anything above 8 must be split. If the project has no
  story-points field (team-managed Kanban), write "Estimate: N points" in the description.
- Priority: Must = High, Should = Medium, Could = Low.

## Before creating
Show the whole backlog as a table (type, summary, epic, priority, points, requirement IDs).
Create only after a yes, epics first, then stories, then sub-tasks. Report the created keys.
