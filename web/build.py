"""Build the standalone HTML page with the current shared issuer catalog."""

import argparse
import csv
import json
import re
from pathlib import Path


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path, help="Destination HTML file")
    parser.add_argument("--gmail-client-id", default="", help="Optional public Google web OAuth client ID")
    args = parser.parse_args()
    if args.gmail_client_id and not re.fullmatch(r"[A-Za-z0-9-]+\.apps\.googleusercontent\.com", args.gmail_client_id):
        parser.error("--gmail-client-id must be a Google web OAuth client ID")
    web_dir = Path(__file__).resolve().parent
    template = (web_dir / "index.template.html").read_text(encoding="utf-8")
    with (web_dir.parent / "data" / "companies.tsv").open(encoding="utf-8", newline="") as source:
        companies = list(csv.reader(source, delimiter="\t"))
    if not companies or any(len(company) != 5 for company in companies):
        raise ValueError("Invalid issuer catalog")
    payload = json.dumps(companies, ensure_ascii=False).replace("<", "\\u003c")
    gmail_source = (web_dir / "gmail.js").read_text(encoding="utf-8")
    page = (template.replace("__CONTACTS_JSON__", payload)
            .replace("__GMAIL_CLIENT_ID_JSON__", json.dumps(args.gmail_client_id))
            .replace("__GMAIL_SCRIPT__", gmail_source))
    args.output.write_text(page, encoding="utf-8")


if __name__ == "__main__":
    main()
