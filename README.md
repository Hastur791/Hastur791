# Deye Cloud Analyzer

A small CLI for pulling data from the [Deye Cloud Open API](https://developer.deyecloud.com)
and turning it into a plain-language report on where your solar/battery
system is leaving savings on the table: export waste, grid dependence,
battery reserve/schedule issues, and round-trip loss.

## Setup

1. Register a developer account at https://developer.deyecloud.com and
   create an application (**Cloud Development → Create Application**) to
   get an `appId` / `appSecret`. This is separate from your normal Deye
   Cloud app login, but you'll use that login's email/password too.
2. Install dependencies:
   ```bash
   pip install -r requirements.txt
   ```
3. Copy `.env.example` to `.env` and fill in your credentials:
   ```bash
   cp .env.example .env
   ```
   `DEYE_REGION` is `eu` (Europe/Africa/Asia-Pacific) or `us`
   (North/South America) depending on which regional app you registered.

Credentials stay local: they're read from `.env` (gitignored), and the
access token is cached in `.deye_token.json` (also gitignored). Nothing
here sends your data anywhere but Deye's own API.

## Usage

```bash
# Find your stationId and deviceSn values
python cli.py stations
python cli.py devices

# Full analysis: fetches the last N days, prints a report, saves CSV
python cli.py analyze --station-id 12345 --days 30 --csv data/last_30_days.csv

# Current live snapshot
python cli.py latest --station-id 12345

# Raw history at any granularity (1=frame/day, 2=day, 3=month, 4=year)
python cli.py history --station-id 12345 --granularity 2 --start 2026-07-01 --end 2026-08-01

# Intraday battery SOC curve for one day -- see exactly when it hits
# min/max, and whether that lines up with your tariff's peak hours
python cli.py soc-curve --device-sn ABC123 --date 2026-08-20
```

Every fetch also saves the raw JSON response under `data/` (gitignored),
so you always have the ground truth even if a report's numbers look off.

## How the report reads your data

Deye's response field names couldn't be confirmed against official docs
while building this (network access to developer.deyecloud.com was
blocked in the build environment) — only the request shapes, from Deye's
own [sample code repo](https://github.com/DeyeCloudDevelopers/deye-openapi-client-sample-code).
So `deye/analyze.py` doesn't hardcode field names; it *discovers* them by
keyword (e.g. any key containing `"generat"` is treated as generation).

If a metric in the report looks wrong or missing, run:

```bash
python cli.py inspect data/<snapshot-file>.json
```

to see the actual keys Deye returned for your account, and adjust
`FIELD_KEYWORDS` in `deye/analyze.py` to match.

## What the report flags

- **Export ratio** — solar sent back to the grid instead of used/stored.
  High with a low feed-in tariff usually means: raise battery max SOC /
  charge current, shift flexible loads into sun hours, or switch to a
  Time-of-Use work mode.
- **Grid dependence ratio** — consumption met by grid import. High
  despite decent generation usually means: battery reserve (min SOC) set
  too high, or a Time-of-Use charge window misaligned with your tariff.
- **High-export / high-import days** — specific dates worth checking with
  `soc-curve` to see the intraday battery behavior.
- **Battery round-trip loss** — charge vs. discharge kWh; a persistently
  high loss can point at outdated firmware or a degrading battery.

## Project layout

```
cli.py              entry point (argparse subcommands)
deye/
  config.py          env var loading
  client.py           API client (auth + station/device endpoints)
  storage.py           raw JSON snapshot saving
  analyze.py            daily-record parsing + summary stats
  report.py              text report + CSV export
data/                 saved raw responses & CSV exports (gitignored)
```
