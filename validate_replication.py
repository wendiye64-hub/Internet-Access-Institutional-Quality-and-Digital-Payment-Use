"""Independent, standard-library checks for the packaged FIN445 replication data."""

from __future__ import annotations

import csv
import hashlib
from collections import Counter
from pathlib import Path


ROOT = Path(__file__).resolve().parent


def read_csv(path: Path) -> list[dict[str, str]]:
    with path.open("r", encoding="utf-8-sig", newline="") as handle:
        return list(csv.DictReader(handle))


def sha256(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as handle:
        for chunk in iter(lambda: handle.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def main() -> None:
    panel = read_csv(ROOT / "results" / "main_panel.csv")
    countries = {row["iso3"]: row for row in read_csv(ROOT / "data" / "countries.csv")}

    assert len(panel) == 493, f"Expected 493 rows, found {len(panel)}"
    assert len({row["iso3"] for row in panel}) == 142
    keys = [(row["iso3"], row["year"]) for row in panel]
    assert len(keys) == len(set(keys)), "Duplicate economy-year rows"
    assert {row["year"] for row in panel} == {"2014", "2017", "2021", "2022", "2024"}

    counts = Counter(row["iso3"] for row in panel)
    assert min(counts.values()) >= 2
    required = ("payment", "rule_law", "internet", "ln_ppp", "urban")
    assert all(all(row[name].strip() for name in required) for row in panel)
    assert all(0 <= float(row["payment"]) <= 100 for row in panel)
    assert all(0 <= float(row["internet"]) <= 100 for row in panel)
    assert all(0 <= float(row["urban"]) <= 100 for row in panel)
    assert all(row["iso3"] in countries for row in panel)
    assert all(countries[row["iso3"]]["is_aggregate"] in {"0", "False", "FALSE"} for row in panel)

    manifest = {row["source"]: row for row in read_csv(ROOT / "data" / "source_manifest.csv")}
    hash_targets = {
        "findex_archived": ROOT / "data" / "findex_raw_2025.csv",
        "countries": ROOT / "data" / "raw" / "countries.json",
        "rule_law": ROOT / "data" / "raw" / "rule_law.json",
        "rule_law_metadata": ROOT / "data" / "raw" / "rule_law_metadata.json",
        "internet": ROOT / "data" / "raw" / "internet.json",
        "urban": ROOT / "data" / "raw" / "urban.json",
        "gdp_ppp": ROOT / "data" / "raw" / "gdp_ppp.json",
        "gdp_real": ROOT / "data" / "raw" / "gdp_real.json",
        "gdp_nominal": ROOT / "data" / "raw" / "gdp_nominal.json",
    }
    for source, path in hash_targets.items():
        assert sha256(path) == manifest[source]["sha256"], f"Hash mismatch: {source}"

    print("PASS: 493 rows, 142 economies, unique keys, valid ranges, no aggregates.")
    print("PASS: all nine archived source hashes match the manifest.")


if __name__ == "__main__":
    main()
