"""Import the program catalog using Firestore's atomic commit API."""
import argparse
import csv
import json
import os
import re
import subprocess
from pathlib import Path
from urllib.request import Request, urlopen


def read_catalog(path):
    rows = []
    seen_ids = set()
    seen_programs = set()
    with path.open(encoding="utf-8-sig", newline="") as source:
        for line, row in enumerate(csv.DictReader(source), start=2):
            key, faculty, name, active = (
                row[column].strip() for column in ("ID", "Faculty", "Program Name", "Active")
            )
            identity = (faculty.casefold(), name.casefold())
            if (not re.fullmatch(r"[a-z0-9-]+", key) or key in seen_ids or
                    not name or not faculty or identity in seen_programs or active not in ("true", "false")):
                raise ValueError(f"Invalid or duplicate program on line {line}")
            seen_ids.add(key)
            seen_programs.add(identity)
            rows.append((key, {"name": {"stringValue": name}, "faculty": {"stringValue": faculty},
                               "active": {"booleanValue": active == "true"}}))
    if not 1 <= len(rows) <= 500:
        raise ValueError("Expected 1 to 500 programs for a single commit")
    return rows


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--project", required=True)
    parser.add_argument("--csv", type=Path, default=Path(__file__).with_name("durham_college_programs.csv"))
    args = parser.parse_args()
    rows = read_catalog(args.csv)
    emulator = os.environ.get("FIRESTORE_EMULATOR_HOST")
    if emulator:
        base, token = "http://" + emulator, "owner"
    else:
        base = "https://firestore.googleapis.com"
        token = os.environ.get("GOOGLE_OAUTH_ACCESS_TOKEN") or subprocess.check_output(
            ["gcloud.cmd" if os.name == "nt" else "gcloud", "auth", "print-access-token"], text=True
        ).strip()
    documents = f"projects/{args.project}/databases/(default)/documents"
    writes = [{"update": {"name": f"{documents}/programs/{key}", "fields": fields},
               "updateMask": {"fieldPaths": list(fields)}} for key, fields in rows]
    request = Request(f"{base}/v1/{documents}:commit", json.dumps({"writes": writes}).encode(),
                      headers={"Authorization": "Bearer " + token, "Content-Type": "application/json"})
    with urlopen(request, timeout=45) as response:
        count = len(json.load(response)["writeResults"])
    print(f"Imported {count} programs into {args.project}.")


if __name__ == "__main__":
    main()
