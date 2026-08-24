"""Render a PeriodSummary as a human-readable text report with concrete
recommendations, and export the underlying daily records to CSV."""
from __future__ import annotations

import csv
from pathlib import Path

from .analyze import DailyRecord, PeriodSummary


def _pct(value: float | None) -> str:
    return f"{value * 100:.1f}%" if value is not None else "n/a"


def render_report(summary: PeriodSummary) -> str:
    lines = [
        f"Deye Cloud analysis -- {summary.days} day(s)",
        "=" * 40,
        f"Generation:          {summary.total_generation_kwh:.1f} kWh",
        f"Consumption:         {summary.total_consumption_kwh:.1f} kWh",
        f"Grid import (buy):   {summary.total_grid_buy_kwh:.1f} kWh",
        f"Grid export (sell):  {summary.total_grid_sell_kwh:.1f} kWh",
        f"Battery charged:     {summary.total_battery_charge_kwh:.1f} kWh",
        f"Battery discharged:  {summary.total_battery_discharge_kwh:.1f} kWh",
        "",
        f"Self-consumption ratio: {_pct(summary.self_consumption_ratio)} of solar used on-site or stored",
        f"Grid dependence ratio:  {_pct(summary.grid_dependence_ratio)} of consumption came from the grid",
        f"Export ratio:           {_pct(summary.export_ratio)} of solar sent back to the grid",
        "",
        "Findings & recommendations:",
    ]

    findings = []
    if summary.export_ratio is not None and summary.export_ratio > 0.30:
        findings.append(
            "- You're exporting a large share of your solar ("
            f"{_pct(summary.export_ratio)}). If your feed-in tariff pays less than your "
            "import rate, consider raising the battery's max SOC / charge current, "
            "shifting flexible loads (EV charging, water heating) to sunny hours, or "
            "switching to a Time-of-Use work mode that favors self-use before export."
        )
    if summary.grid_dependence_ratio is not None and summary.grid_dependence_ratio > 0.40:
        findings.append(
            "- A large share of consumption still comes from the grid ("
            f"{_pct(summary.grid_dependence_ratio)}). Check the battery's minimum SOC "
            "(reserve) setting -- if it's high, you may be able to lower it and use more "
            "stored solar before importing. Also confirm Time-of-Use grid-charge windows "
            "are set to your cheapest tariff hours, not draining the battery early."
        )
    if summary.high_export_days:
        sample = ", ".join(summary.high_export_days[:5])
        more = f" (+{len(summary.high_export_days) - 5} more)" if len(summary.high_export_days) > 5 else ""
        findings.append(
            f"- Days with heavy export relative to generation: {sample}{more}. "
            "On these days the battery likely filled up early -- there was spare "
            "capacity to store more than was captured."
        )
    if summary.high_import_days:
        sample = ", ".join(summary.high_import_days[:5])
        more = f" (+{len(summary.high_import_days) - 5} more)" if len(summary.high_import_days) > 5 else ""
        findings.append(
            f"- Days with notable grid import despite decent generation: {sample}{more}. "
            "Check the SOC curve for these days (`cli.py soc-curve`) -- the battery may "
            "be emptying before evening peak, or a work-mode/tariff-schedule mismatch "
            "may be forcing grid use early."
        )
    if summary.total_battery_charge_kwh and summary.total_battery_discharge_kwh:
        round_trip_loss = 1 - (summary.total_battery_discharge_kwh / summary.total_battery_charge_kwh)
        if round_trip_loss > 0.15:
            findings.append(
                f"- Battery round-trip loss looks high (~{_pct(round_trip_loss)}). Some loss "
                "is normal (~10-15%), but check for firmware updates or a degrading "
                "battery if it's consistently higher."
            )

    if not findings:
        findings.append(
            "- No major inefficiencies detected from the daily totals available. "
            "For finer-grained tuning, pull an intraday SOC curve with `cli.py soc-curve` "
            "on a representative day and compare it against your tariff's peak hours."
        )

    lines.extend(findings)
    return "\n".join(lines)


def write_csv(records: list[DailyRecord], path: Path) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    with path.open("w", newline="") as f:
        writer = csv.writer(f)
        writer.writerow(
            [
                "date",
                "generation_kwh",
                "consumption_kwh",
                "grid_buy_kwh",
                "grid_sell_kwh",
                "battery_charge_kwh",
                "battery_discharge_kwh",
            ]
        )
        for r in records:
            writer.writerow(
                [
                    r.date,
                    r.generation_kwh,
                    r.consumption_kwh,
                    r.grid_buy_kwh,
                    r.grid_sell_kwh,
                    r.battery_charge_kwh,
                    r.battery_discharge_kwh,
                ]
            )
