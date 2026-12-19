---
name: verify
description: Check that a change to paper-distill-mcp works before committing. Run the checks, call the changed tool through the real MCP server, and show that one input that should be rejected is rejected.
---

# Verify a change

Works from a fresh clone, offline, with no API keys and no real data.

1. Run `bash scripts/check.sh`. Keep its last lines for the report.

2. Call the changed tool through the server, not by importing its function, so argument parsing and validation run too:

```python
import asyncio, os, tempfile
os.environ["PAPER_DISTILL_DATA_DIR"] = tempfile.mkdtemp()
from fastmcp import Client
from mcp_server.server import mcp

PAPER = {"title": "A test paper", "authors": ["Ada Lovelace"], "year": 2026, "doi": "10.1234/test"}

async def main():
    async with Client(mcp) as c:
        # swap in the tool and arguments you changed
        r = await c.call_tool("generate_digest", {"papers": [PAPER], "date": "2026-11-22"})
        print("is_error:", r.is_error)

asyncio.run(main())
```

Run it with `.venv/bin/python` from the repo root.

3. Try one thing that should fail, and show that it does:
   - For a tool that writes files: pass a path in a path-like argument, such as `"date": "../../outside"` for generate_digest, and show the ToolError.
   - For the HTTP transport: start `PAPER_DISTILL_HTTP_TOKEN=test-token .venv/bin/paper-distill-mcp --transport http --port 8799 --data-dir "$(mktemp -d)"`, send `curl -s -o /dev/null -w '%{http_code}' -X POST http://127.0.0.1:8799/mcp` without the token, and show the 401. Stop the server afterwards.

4. Report: the commands you ran, their output (check lines, tool result, the rejection), and anything you could not check.
