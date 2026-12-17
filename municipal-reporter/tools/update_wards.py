"""Refresh the City of Tshwane ward boundaries used by Street Fault Log.

Downloads the ward outlines that findmyward.co.za publishes (from the Municipal
Demarcation Board / Electoral Commission data), keeps only the fields the app needs,
and writes municipal-reporter/wards/tshwane.geojson.

  python3 municipal-reporter/tools/update_wards.py            # refresh the GeoJSON file
  python3 municipal-reporter/tools/update_wards.py --sql 79   # also print SQL that opens Ward 79

Standard library only.
"""
import argparse
import json
import pathlib
import urllib.request

SOURCE = "https://findmyward.co.za/wards/TSH.geojson"
OUT = pathlib.Path(__file__).resolve().parent.parent / "wards" / "tshwane.geojson"


def download():
    req = urllib.request.Request(SOURCE, headers={"User-Agent": "street-fault-log-ward-update"})
    with urllib.request.urlopen(req, timeout=60) as r:
        data = json.load(r)
    feats = []
    for f in data["features"]:
        p, g = f["properties"], f["geometry"]
        if g["type"] != "Polygon":
            raise SystemExit(f"{p.get('name')}: expected a Polygon, got {g['type']}")
        feats.append({
            "type": "Feature",
            "properties": {
                "code": p["code"],
                "ward": int(p["wardNumber"]),
                "name": p["name"],
                "suburbs": p.get("suburbs", []),
            },
            "geometry": {"type": "Polygon", "coordinates": [g["coordinates"][0]]},
        })
    feats.sort(key=lambda f: f["properties"]["ward"])
    return {
        "type": "FeatureCollection",
        "municipality": "City of Tshwane Metropolitan Municipality (TSH)",
        "source": SOURCE,
        "attribution": "Ward boundaries: Municipal Demarcation Board / Electoral Commission of South Africa, via findmyward.co.za",
        "features": feats,
    }


def ward_sql(fc, number):
    f = next((f for f in fc["features"] if f["properties"]["ward"] == number), None)
    if not f:
        raise SystemExit(f"No ward {number} in the file")
    p = f["properties"]
    # The app stores outlines as [[lat, lng], ...]; GeoJSON is [lng, lat].
    pts = json.dumps([[lat, lng] for lng, lat in f["geometry"]["coordinates"][0][:-1]], separators=(",", ":"))
    return (
        f"insert into public.areas (name, points, ward_code, ward_number)\n"
        f"select '{p['name']}', '{pts}'::jsonb, '{p['code']}', {number}\n"
        f"where not exists (select 1 from public.areas where ward_code = '{p['code']}' and active);\n"
    )


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--sql", type=int, metavar="WARD", help="print SQL that opens this ward for reports")
    a = ap.parse_args()
    fc = download()
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(json.dumps(fc, separators=(",", ":")) + "\n")
    print(f"Wrote {len(fc['features'])} wards to {OUT}")
    if a.sql:
        print(ward_sql(fc, a.sql))


if __name__ == "__main__":
    main()
