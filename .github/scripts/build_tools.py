"""Use matching BuildTools for a full build or just the requested platform."""

import hashlib
import json
import os
import re
import subprocess
import sys
import tarfile
from pathlib import Path

REPOSITORY = "JasonLeon01/Ludork"
PLATFORMS = ("macos-arm64", "windows-x64")


def api(endpoint):
    return json.loads(
        subprocess.check_output(["gh", "api", f"repos/{REPOSITORY}/actions/{endpoint}"])
    )


def select(platforms=PLATFORMS):
    workflow = "export-buildtools.yml"
    expected = {f"Ludork-BuildTools-{platform}.tar.gz": platform for platform in platforms}
    page = 1
    while True:
        runs = api(f"workflows/{workflow}/runs?branch=main&status=success&per_page=100&page={page}")["workflow_runs"]
        for run in runs:
            if (
                run["path"] != f".github/workflows/{workflow}"
                or run["head_repository"]["full_name"] != REPOSITORY
                or run["head_branch"] != "main"
                or run["conclusion"] != "success"
                or run["event"] not in ("push", "workflow_dispatch")
            ):
                continue
            archives = {}
            for artifact in api(f"runs/{run['id']}/artifacts?per_page=100")["artifacts"]:
                platform = expected.get(artifact["name"])
                if platform is None or artifact["expired"]:
                    continue
                archives[platform] = {"id": artifact["id"], "digest": artifact["digest"]}
            if len(archives) == len(platforms):
                print(f"Using {REPOSITORY}@{run['head_sha']} from {run['html_url']}")
                return archives
        if len(runs) < 100:
            raise SystemExit(
                f"No BuildTools for {', '.join(platforms)}. Run Export BuildTools on Ludork main."
            )
        page += 1


def install(artifact):
    digest = artifact["digest"]
    if not re.fullmatch(r"sha256:[0-9a-f]{64}", digest):
        raise SystemExit("Missing Ludork artifact SHA-256")
    directory = Path(os.environ["RUNNER_TEMP"])
    archive = directory / "ludork.tar.gz"
    endpoint = f"repos/{REPOSITORY}/actions/artifacts/{int(artifact['id'])}/zip"
    # Ludork uploads raw tarballs with archive: false, including on the /zip endpoint.
    with archive.open("wb") as output:
        subprocess.run(["gh", "api", endpoint], stdout=output, check=True)
    with archive.open("rb") as stream:
        if "sha256:" + hashlib.file_digest(stream, "sha256").hexdigest() != digest:
            raise SystemExit("BuildTools SHA-256 mismatch")
    with tarfile.open(archive, "r:gz") as bundle:
        bundle.extractall(directory / "ludork", filter="data")


if __name__ == "__main__":
    if sys.argv[1] == "select":
        archives = select()
        with open(os.environ["GITHUB_OUTPUT"], "a", encoding="utf-8") as output:
            print("archives=" + json.dumps(archives), file=output)
    else:
        archive = os.environ.get("ARCHIVE")
        if archive:
            install(json.loads(archive))
        else:
            platform = sys.argv[2]
            install(select((platform,))[platform])
