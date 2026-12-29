#!/usr/bin/env python3
"""List saved OpenCode permissions for all known projects through the HTTP API."""

import argparse
import json
import subprocess
import sys
from urllib.parse import urlencode


def api_get(path: str):
    result = subprocess.run(
        ["opencode", "api", "get", path],
        capture_output=True,
        text=True,
        check=False,
    )
    if result.returncode != 0:
        detail = result.stderr.strip() or result.stdout.strip()
        raise RuntimeError(f"opencode api get {path} a échoué : {detail}")
    return json.loads(result.stdout)


def main() -> None:
    parser = argparse.ArgumentParser(
        description="Lister les permissions persistantes de tous les projets connus via l’API OpenCode."
    )
    parser.add_argument(
        "--include-archived",
        action="store_true",
        help="Inclure les projets archivés dans la liste.",
    )
    args = parser.parse_args()

    projects_path = "/api/project?archived=true" if args.include_archived else "/api/project"
    projects = api_get(projects_path)
    output = []

    for project in projects:
        query = urlencode({"projectID": project["id"]})
        response = api_get(f"/api/permission/saved?{query}")
        permissions = response.get("data", [])
        output.append(
            {
                "projectID": project["id"],
                "canonical": project.get("canonical"),
                "permissionCount": len(permissions),
                "permissions": permissions,
            }
        )

    total = sum(item["permissionCount"] for item in output)
    print(
        json.dumps(
            {
                "projectCount": len(output),
                "permissionCount": total,
                "projects": output,
            },
            ensure_ascii=False,
            indent=2,
        )
    )


if __name__ == "__main__":
    try:
        main()
    except (RuntimeError, json.JSONDecodeError, KeyError) as error:
        print(f"Erreur : {error}", file=sys.stderr)
        sys.exit(1)
