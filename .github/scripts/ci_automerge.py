"""Trusted-main CI gate. Never execute or checkout PR-controlled code."""
import ast
import json
import os
from pathlib import Path
import re
import urllib.error
import urllib.parse
import urllib.request

REPO = "melkyfb/HematoOS"
BATCH = {
    87: "codex/anonymous-read-only-seal",
    88: "codex/physical-contiguous-frames",
    89: "codex/hemofs-persisted-mutation-replay",
    90: "codex/virtio-gpu-feature-policy",
    91: "codex/desktop-live-minimize-restore",
    92: "codex/hemoguard-persisted-reconciliation",
}
WORKFLOWS = Path(".github/workflows")


def eligible(pr):
    head, base = pr["head"], pr["base"]
    branch = head["ref"]
    opted_in = BATCH.get(pr["number"]) == branch or branch.startswith("codex/automerge/")
    return (opted_in and pr["state"] == "open" and not pr["draft"]
            and pr["user"]["login"] == "melkyfb"
            and (head.get("repo") or {}).get("full_name") == REPO
            and base["repo"]["full_name"] == REPO and base["ref"] == "main")


def matches(path, pattern):
    if pattern.endswith("/**") and not any(c in pattern[:-3] for c in "*?[]!"):
        return path.startswith(pattern[:-2])
    if any(c in pattern for c in "*?[]!"):
        raise ValueError("Unsupported workflow path filter; manual review required")
    return path == pattern


def required_workflows(paths, directory=WORKFLOWS):
    """Parse only the existing literal, positive path lists; fail closed otherwise."""
    required = set()
    for file in sorted(directory.glob("*.y*ml")):
        source = file.read_text(encoding="utf-8")
        if not re.search(r"(?m)^  pull_request:\s*$", source):
            if "pull_request:" in source and file.name != "ci-automerge.yml":
                raise ValueError("Unsupported pull_request trigger")
            continue
        if file.name == "ci-automerge.yml":
            continue
        header = re.search(r"(?m)^name: (.+)$", source)
        section = re.search(r"(?m)^  pull_request:\s*\n((?:    [^\n]+\n)+)", source)
        if not header or not section:
            raise ValueError("Cannot read workflow trigger")
        line = re.fullmatch(r"    paths: (\[[^\n]+\])\n", section.group(1))
        if not line:
            raise ValueError("Unrecognized pull_request filters: " + file.name)
        patterns = ast.literal_eval(line.group(1))
        if not isinstance(patterns, list) or not patterns or not all(isinstance(x, str) for x in patterns):
            raise ValueError("Invalid workflow paths")
        decisions = [matches(path, pattern) for path in paths for pattern in patterns]
        if any(decisions):
            required.add(header.group(1))
    return required


def all_green(required, runs, checks, statuses, sha):
    if not required or not runs or not checks:
        return False
    latest = {}
    for run in runs:
        if run.get("head_sha") != sha or run.get("event") != "pull_request":
            return False
        key = run["name"]
        order = (run["run_number"], run["run_attempt"], run["id"])
        if key not in latest or order > latest[key][0]:
            latest[key] = (order, run)
    if not required.issubset(latest):
        return False
    return (all(run["status"] == "completed" and run["conclusion"] == "success"
                for _, run in latest.values())
            and all(check["status"] == "completed" and check["conclusion"] == "success"
                    for check in checks)
            and all(status["state"] == "success" for status in statuses))


def request(path, method="GET", payload=None):
    url = "https://api.github.com/repos/" + REPO + path
    data = None if payload is None else json.dumps(payload).encode("utf-8")
    req = urllib.request.Request(url, data=data, method=method, headers={
        "Authorization": "Bearer " + os.environ["GH_TOKEN"],
        "Accept": "application/vnd.github+json",
        "Content-Type": "application/json",
        "X-GitHub-Api-Version": "2022-11-28",
        "User-Agent": "HematoOS-ci-automerge",
    })
    with urllib.request.urlopen(req, timeout=25) as response:
        return json.load(response)


def pages(path, key=None):
    """Bound pagination; never silently truncate data used for gating."""
    result = []
    joiner = "&" if "?" in path else "?"
    for index in range(1, 11):
        response = request(f"{path}{joiner}per_page=100&page={index}")
        items = response if key is None else response[key]
        result.extend(items)
        if len(items) < 100:
            return result
    raise ValueError("Pagination limit; manual review required")


def trusted_main_unchanged():
    return request("/git/ref/heads/main")["object"]["sha"] == os.environ["GITHUB_SHA"]


def try_merge(pr):
    number = pr["number"]
    label = f"PR #{number}"
    detail = request(f"/pulls/{number}")
    if not eligible(detail) or detail.get("mergeable") is not True or detail.get("mergeable_state") != "clean":
        print(label, "not eligible or mergeability not clean")
        return False
    sha = detail["head"]["sha"]
    files = pages(f"/pulls/{number}/files")
    if len(files) != detail["changed_files"]:
        print(label, "incomplete file list")
        return False
    paths = [p for file in files for p in (file["filename"], file.get("previous_filename")) if p]
    if any(p.startswith(".github/") or p in ("AGENTS.md", "CONTRIBUTING.md") for p in paths):
        print(label, "workflow/policy changes require human review")
        return False
    needed = required_workflows(paths)
    if not needed:
        print(label, "no applicable CI workflow; manual review required")
        return False
    runs = pages("/actions/runs?head_sha=" + sha + "&event=pull_request", "workflow_runs")
    # Exclude runs for another branch/PR even if they reuse the same commit.
    runs = [r for r in runs if r["head_branch"] == detail["head"]["ref"]
            and (r.get("head_repository") or {}).get("full_name") == REPO
            and any(p["number"] == number for p in r.get("pull_requests", []))]
    checks = pages("/commits/" + sha + "/check-runs?filter=latest", "check_runs")
    statuses = request("/commits/" + sha + "/status")["statuses"]
    print(label, "requires:", ", ".join(sorted(needed)))
    for run in runs:
        print("  ", run["name"], run["status"], run["conclusion"], run["html_url"])
    if not all_green(needed, runs, checks, statuses, sha):
        print(label, "blocked by missing, pending or non-success CI")
        return False
    if any(review["state"] == "CHANGES_REQUESTED" for review in pages(f"/pulls/{number}/reviews")):
        print(label, "review requests changes")
        return False
    # Recheck the precise head and the trusted gate revision before mutation.
    current = request(f"/pulls/{number}")
    if (not eligible(current) or current["head"]["sha"] != sha
            or current.get("mergeable_state") != "clean" or not trusted_main_unchanged()):
        print(label, "head/base changed or mergeability no longer clean")
        return False
    response = request(f"/pulls/{number}/merge", "PUT", {"sha": sha, "merge_method": "squash"})
    if response.get("merged") is not True:
        raise RuntimeError(label + " merge rejected")
    print(label, "merged", response["sha"])
    return True


def main():
    if os.environ.get("GITHUB_REPOSITORY") != REPO or os.environ.get("GITHUB_REF") != "refs/heads/main":
        raise RuntimeError("Gate must run from the trusted main repository")
    if not trusted_main_unchanged():
        print("Trusted main advanced; retry at the next event")
        return
    for pr in sorted(pages("/pulls?state=open&base=main"), key=lambda item: item["number"]):
        if not eligible(pr):
            continue
        if try_merge(pr):
            # The gate revision was just advanced. Re-evaluate subsequent
            # PRs on a new workflow run, not from a stale policy checkout.
            return


if __name__ == "__main__":
    main()
