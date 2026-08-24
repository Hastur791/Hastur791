"""Turn raw Deye Cloud history data into an energy-usage analysis.

Deye's exact response field names couldn't be confirmed from official docs
in this environment (network egress to developer.deyecloud.com is
blocked), only their request shapes. So instead of hardcoding field names
that might be wrong, this module *discovers* them: for each metric it
looks for the first record key whose name contains a recognizable
keyword (case-insensitive substring match).

Run `python cli.py inspect <snapshot.json>` after your first fetch to see
the actual keys Deye returns for your account, and adjust FIELD_KEYWORDS
below if a metric isn't being picked up correctly.
"""
from __future__ import annotations

from dataclasses import dataclass, field

# metric name -> substrings to look for in a record's keys, in priority order
FIELD_KEYWORDS: dict[str, tuple[str, ...]] = {
    "date": ("startat", "date", "time"),
    "generation": ("generat", "pv"),
    "consumption": ("consum", "usage", "load"),
    "grid_buy": ("buy", "import"),
    "grid_sell": ("sell", "export"),
    "battery_charge": ("charg",),
    "battery_discharge": ("discharg",),
    "soc": ("soc",),
}


def _find_key(record: dict, keywords: tuple[str, ...]) -> str | None:
    for kw in keywords:
        for key in record:
            lk = key.lower()
            if kw == "charg" and "discharg" in lk:
                continue  # "discharge" also contains "charg" -- don't let it win that match
            if kw in lk:
                return key
    return None


def _as_float(value) -> float | None:
    if value is None:
        return None
    try:
        return float(value)
    except (TypeError, ValueError):
        return None


def _extract_records(history_payload: dict) -> list[dict]:
    """Deye list endpoints commonly nest the array under 'data' or
    'dataList'; fall back to the payload itself if it's already a list."""
    for key in ("data", "dataList", "records", "list"):
        value = history_payload.get(key)
        if isinstance(value, list):
            return value
    if isinstance(history_payload, list):
        return history_payload
    return []


@dataclass
class DailyRecord:
    date: str | None
    generation_kwh: float | None
    consumption_kwh: float | None
    grid_buy_kwh: float | None
    grid_sell_kwh: float | None
    battery_charge_kwh: float | None
    battery_discharge_kwh: float | None
    raw: dict = field(repr=False, default_factory=dict)


def parse_daily_records(history_payload: dict) -> list[DailyRecord]:
    records = _extract_records(history_payload)
    parsed = []
    for rec in records:
        keyed = {
            metric: _find_key(rec, kws)
            for metric, kws in FIELD_KEYWORDS.items()
            if metric != "soc"
        }
        parsed.append(
            DailyRecord(
                date=rec.get(keyed["date"]) if keyed["date"] else None,
                generation_kwh=_as_float(rec.get(keyed["generation"])) if keyed["generation"] else None,
                consumption_kwh=_as_float(rec.get(keyed["consumption"])) if keyed["consumption"] else None,
                grid_buy_kwh=_as_float(rec.get(keyed["grid_buy"])) if keyed["grid_buy"] else None,
                grid_sell_kwh=_as_float(rec.get(keyed["grid_sell"])) if keyed["grid_sell"] else None,
                battery_charge_kwh=_as_float(rec.get(keyed["battery_charge"])) if keyed["battery_charge"] else None,
                battery_discharge_kwh=_as_float(rec.get(keyed["battery_discharge"]))
                if keyed["battery_discharge"]
                else None,
                raw=rec,
            )
        )
    return parsed


@dataclass
class PeriodSummary:
    days: int
    total_generation_kwh: float
    total_consumption_kwh: float
    total_grid_buy_kwh: float
    total_grid_sell_kwh: float
    total_battery_charge_kwh: float
    total_battery_discharge_kwh: float
    self_consumption_ratio: float | None  # of generation, how much you used directly/via battery
    grid_dependence_ratio: float | None  # of consumption, how much came from the grid
    export_ratio: float | None  # of generation, how much was exported instead of used/stored
    high_export_days: list[str]  # days that exported a lot -- possible undersized/misconfigured battery
    high_import_days: list[str]  # days that bought a lot despite having generation -- worth checking


def _sum(values: list[float | None]) -> float:
    return sum(v for v in values if v is not None)


def summarize(records: list[DailyRecord]) -> PeriodSummary:
    gen = _sum([r.generation_kwh for r in records])
    con = _sum([r.consumption_kwh for r in records])
    buy = _sum([r.grid_buy_kwh for r in records])
    sell = _sum([r.grid_sell_kwh for r in records])
    charge = _sum([r.battery_charge_kwh for r in records])
    discharge = _sum([r.battery_discharge_kwh for r in records])

    self_consumption_ratio = (gen - sell) / gen if gen else None
    grid_dependence_ratio = buy / con if con else None
    export_ratio = sell / gen if gen else None

    # Flag outlier days: exported/imported meaningfully more than half the
    # period's own daily average, and generation data was actually present.
    gen_days = [r for r in records if r.generation_kwh is not None]
    avg_gen = _sum([r.generation_kwh for r in gen_days]) / len(gen_days) if gen_days else 0

    high_export_days = [
        r.date
        for r in records
        if r.date and r.grid_sell_kwh is not None and r.generation_kwh and r.grid_sell_kwh > 0.5 * r.generation_kwh
    ]
    high_import_days = [
        r.date
        for r in records
        if r.date
        and r.grid_buy_kwh is not None
        and r.generation_kwh is not None
        and r.generation_kwh >= 0.5 * avg_gen  # had reasonable sun, but still bought a lot
        and r.consumption_kwh
        and r.grid_buy_kwh > 0.4 * r.consumption_kwh
    ]

    return PeriodSummary(
        days=len(records),
        total_generation_kwh=gen,
        total_consumption_kwh=con,
        total_grid_buy_kwh=buy,
        total_grid_sell_kwh=sell,
        total_battery_charge_kwh=charge,
        total_battery_discharge_kwh=discharge,
        self_consumption_ratio=self_consumption_ratio,
        grid_dependence_ratio=grid_dependence_ratio,
        export_ratio=export_ratio,
        high_export_days=high_export_days,
        high_import_days=high_import_days,
    )
