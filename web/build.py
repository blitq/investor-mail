"""Build the standalone HTML page and, optionally, Cloudflare Pages headers."""

import argparse
import base64
import csv
import hashlib
import json
from pathlib import Path


def csp_hash(text):
    digest = hashlib.sha256(text.encode("utf-8")).digest()
    return "'sha256-" + base64.b64encode(digest).decode("ascii") + "'"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path, help="Destination HTML file")
    parser.add_argument("--headers", action="store_true", help="Generate _headers beside the HTML for Cloudflare Pages")
    args = parser.parse_args()
    web_dir = Path(__file__).resolve().parent
    template = (web_dir / "index.template.html").read_text(encoding="utf-8")
    companies = []
    symbols = set()
    for filename, index in [("companies.tsv", "S&P 500"), ("russell2000.tsv", "Russell 2000")]:
        with (web_dir.parent / "data" / filename).open(encoding="utf-8", newline="") as source:
            rows = list(csv.reader(source, delimiter="\t"))
        if not rows or any(len(row) != 5 for row in rows):
            raise ValueError(f"Invalid issuer catalog: {filename}")
        for row in rows:
            for ticker in row[0].split("/"):
                if not ticker or ticker in symbols:
                    raise ValueError(f"Missing or duplicate ticker: {ticker}")
                symbols.add(ticker)
            companies.append([*row, index])
    companies.sort(key=lambda row: row[0])
    payload = json.dumps(companies, ensure_ascii=False).replace("<", "\\u003c")
    page = template.replace("__CONTACTS_JSON__", payload)
    if args.headers:
        if page.count("<script>") != 1 or page.count("<style>") != 1:
            raise ValueError("Expected one executable script and one stylesheet for the CSP")
        script = page.split("<script>", 1)[1].split("</script>", 1)[0]
        style = page.split("<style>", 1)[1].split("</style>", 1)[0]
        headers = (web_dir / "_headers").read_text(encoding="utf-8")
        headers = headers.replace("__SCRIPT_HASH__", csp_hash(script)).replace("__STYLE_HASH__", csp_hash(style))
        args.output.with_name("_headers").write_text(headers, encoding="utf-8", newline="\n")
    args.output.write_text(page, encoding="utf-8", newline="\n")


if __name__ == "__main__":
    main()
