# Business Analyst plugin

A Claude plugin that acts as a business analyst for websites, mobile apps, systems and documents.
It drafts requirements, writes Confluence pages and builds Jira backlogs, kept separate per project.

## Contents
- `skills/business-analyst/SKILL.md`: the workflow Claude follows
- `skills/business-analyst/projects/`: one file per project (Confluence space, Jira project, glossary)
- `skills/business-analyst/references/`: Confluence and Jira conventions, plus checklists per deliverable type
- `skills/business-analyst/templates/`: requirements page, user story, meeting notes, status report
- `commands/`: `/ba-requirements`, `/ba-backlog`, `/ba-new-project`

## Connections
Confluence and Jira are reached through the **Atlassian connector** (claude.ai → Settings → Connectors),
signed in to `tshwanereports11.atlassian.net`. Without it, Claude drafts pages and backlogs as text for you to paste.

## Adding a project
Run `/ba-new-project <name>`, or copy `projects/_template.md` and fill it in.
