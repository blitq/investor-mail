"""Build the standalone HTML page with the current shared issuer catalog."""

import argparse
import csv
import json
from pathlib import Path


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path, help="Destination HTML file")
    args = parser.parse_args()
    web_dir = Path(__file__).resolve().parent
    template = (web_dir / "index.template.html").read_text(encoding="utf-8")
    with (web_dir.parent / "data" / "companies.tsv").open(encoding="utf-8", newline="") as source:
        companies = list(csv.reader(source, delimiter="\t"))
    if not companies or any(len(company) != 5 for company in companies):
        raise ValueError("Invalid issuer catalog")
    payload = json.dumps(companies, ensure_ascii=False).replace("<", "\\u003c")
    args.output.write_text(template.replace("__CONTACTS_JSON__", payload), encoding="utf-8")


if __name__ == "__main__":
    main()
