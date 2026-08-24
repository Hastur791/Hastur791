#!/usr/bin/env python3
"""Command-line tool for pulling and analyzing your Deye Cloud data.

Setup:
    pip install -r requirements.txt
    cp .env.example .env   # then fill in your credentials

Typical flow:
    python cli.py stations                                  # find your stationId
    python cli.py analyze --station-id 12345 --days 30       # report + CSV
    python cli.py devices                                    # find a battery deviceSn
    python cli.py soc-curve --device-sn ABC123 --date 2026-08-20
"""
from __future__ import annotations

import argparse
import json
import sys
from datetime import date, timedelta
from pathlib import Path

from deye.analyze import parse_daily_records, summarize
from deye.client import DeyeAPIError, DeyeClient
from deye.config import DeyeConfig
from deye.report import render_report, write_csv
from deye.storage import save_snapshot


def _client() -> DeyeClient:
    return DeyeClient(DeyeConfig.from_env())


def _print_json(payload: dict) -> None:
    print(json.dumps(payload, indent=2, ensure_ascii=False))


def cmd_stations(args: argparse.Namespace) -> None:
    client = _client()
    payload = client.station_list(page=args.page, size=args.size)
    save_snapshot("station_list", payload)
    _print_json(payload)


def cmd_devices(args: argparse.Namespace) -> None:
    client = _client()
    payload = client.device_list(page=args.page, size=args.size)
    save_snapshot("device_list", payload)
    _print_json(payload)


def cmd_latest(args: argparse.Namespace) -> None:
    client = _client()
    payload = client.station_latest(args.station_id)
    save_snapshot(f"station_{args.station_id}_latest", payload)
    _print_json(payload)


def cmd_history(args: argparse.Namespace) -> None:
    client = _client()
    payload = client.station_history(args.station_id, args.granularity, args.start, args.end)
    path = save_snapshot(f"station_{args.station_id}_history", payload)
    print(f"Saved raw response to {path}")
    _print_json(payload)


def cmd_device_history(args: argparse.Namespace) -> None:
    client = _client()
    measure_points = args.measure_points.split(",") if args.measure_points else None
    payload = client.device_history(
        args.device_sn, args.granularity, args.start, args.end, measure_points
    )
    path = save_snapshot(f"device_{args.device_sn}_history", payload)
    print(f"Saved raw response to {path}")
    _print_json(payload)


def cmd_soc_curve(args: argparse.Namespace) -> None:
    """Convenience wrapper: pulls one day's frame-level SOC curve."""
    client = _client()
    payload = client.device_history(args.device_sn, granularity=1, start_at=args.date, measure_points=["SOC"])
    path = save_snapshot(f"device_{args.device_sn}_soc_{args.date}", payload)
    print(f"Saved raw response to {path}")
    _print_json(payload)


def cmd_measure_points(args: argparse.Namespace) -> None:
    client = _client()
    payload = client.device_measure_points(args.device_sn)
    _print_json(payload)


def cmd_analyze(args: argparse.Namespace) -> None:
    client = _client()
    end = date.today()
    start = end - timedelta(days=args.days)
    payload = client.station_history(
        args.station_id, granularity=2, start_at=start.isoformat(), end_at=end.isoformat()
    )
    snapshot_path = save_snapshot(f"station_{args.station_id}_analysis", payload)

    records = parse_daily_records(payload)
    if not records:
        print(
            f"No daily records found in the response (saved raw JSON to {snapshot_path} -- "
            "inspect it to check the payload shape / your date range).",
            file=sys.stderr,
        )
        sys.exit(1)

    summary = summarize(records)
    print(render_report(summary))

    if args.csv:
        write_csv(records, Path(args.csv))
        print(f"\nWrote daily records to {args.csv}")


def cmd_inspect(args: argparse.Namespace) -> None:
    """Pretty-print one snapshot's structure so you can sanity-check field
    names against deye/analyze.py's FIELD_KEYWORDS."""
    payload = json.loads(Path(args.snapshot).read_text())
    print(json.dumps(payload, indent=2, ensure_ascii=False)[: args.max_chars])


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = parser.add_subparsers(dest="command", required=True)

    p = sub.add_parser("stations", help="List your stations (find stationId)")
    p.add_argument("--page", type=int, default=1)
    p.add_argument("--size", type=int, default=50)
    p.set_defaults(func=cmd_stations)

    p = sub.add_parser("devices", help="List your devices (find deviceSn)")
    p.add_argument("--page", type=int, default=1)
    p.add_argument("--size", type=int, default=50)
    p.set_defaults(func=cmd_devices)

    p = sub.add_parser("latest", help="Current snapshot for a station")
    p.add_argument("--station-id", type=int, required=True)
    p.set_defaults(func=cmd_latest)

    p = sub.add_parser("history", help="Raw daily/monthly/yearly history for a station")
    p.add_argument("--station-id", type=int, required=True)
    p.add_argument("--granularity", type=int, default=2, choices=[1, 2, 3, 4])
    p.add_argument("--start", required=True, help="yyyy-MM-dd (day) / yyyy-MM (month) / yyyy (year)")
    p.add_argument("--end", required=True)
    p.set_defaults(func=cmd_history)

    p = sub.add_parser("device-history", help="Raw history for one device")
    p.add_argument("--device-sn", required=True)
    p.add_argument("--granularity", type=int, default=2, choices=[1, 2, 3, 4])
    p.add_argument("--start", required=True)
    p.add_argument("--end")
    p.add_argument("--measure-points", help="Comma-separated, required for granularity=1, e.g. SOC")
    p.set_defaults(func=cmd_device_history)

    p = sub.add_parser("soc-curve", help="Intraday battery SOC curve for one day")
    p.add_argument("--device-sn", required=True)
    p.add_argument("--date", required=True, help="yyyy-MM-dd")
    p.set_defaults(func=cmd_soc_curve)

    p = sub.add_parser("measure-points", help="List available measure points for a device")
    p.add_argument("--device-sn", required=True)
    p.set_defaults(func=cmd_measure_points)

    p = sub.add_parser("analyze", help="Fetch recent daily history and produce a report")
    p.add_argument("--station-id", type=int, required=True)
    p.add_argument("--days", type=int, default=30, help="How many days back to analyze (max ~31)")
    p.add_argument("--csv", help="Optional path to also write the daily records as CSV")
    p.set_defaults(func=cmd_analyze)

    p = sub.add_parser("inspect", help="Pretty-print a saved raw JSON snapshot from data/")
    p.add_argument("snapshot")
    p.add_argument("--max-chars", type=int, default=4000)
    p.set_defaults(func=cmd_inspect)

    return parser


def main() -> None:
    parser = build_parser()
    args = parser.parse_args()
    try:
        args.func(args)
    except (RuntimeError, DeyeAPIError) as exc:
        print(f"Error: {exc}", file=sys.stderr)
        sys.exit(1)


if __name__ == "__main__":
    main()
