# paper-distill-mcp

Check: `bash scripts/check.sh` (the same smoke and security tests CI runs, offline, in a temp data dir). Done means it passes and the verify skill was followed, with its output in your report.

- This public repo holds framework and process decisions meant for every user. The maintainer's own ranking and journal preferences live only in her local copy, so don't add personal preferences here.
- Publishing a GitHub release triggers the PyPI and GHCR publish in .github/workflows/publish.yml, and a PyPI version can't be reused, so releases and version bumps are hers. Prepare them and stop.
- Any new tool argument that leads to a file being written goes through the helpers in generate/validation.py, because a path traversal through a tool argument was reported and fixed in 0.2.5.
- Tests and checks use a temporary PAPER_DISTILL_DATA_DIR, never her real data folder.
