# Stack — {{WHERE THIS RUN EXECUTES}}
 
<!--
Declared facts about THIS environment, given to the run. The stack is a property of the
machine — set by the base image, or by the host you're running natively on — not a
per-spiral choice. If anything here contradicts what the environment actually provides,
STOP AND REPORT IT rather than working around it.
status: authored (GIVEN to the run, not agent-composed).
-->
 
- **{{OS / base}}** — {{e.g. "Linux container, Ubuntu 24.04" or "Windows 11 host, native"}}
- **{{Runtime + SDK versions}}** installed; target **{{the framework this project builds for}}**.
- **{{Test framework}}** for tests.
- {{Other runtimes present but not the default stack — name them so the agent doesn't assume they're the target.}}
- {{**Environment quirks already handled.** Anything configured at image-build or host-setup that would otherwise look like a code bug. Naming it here stops an agent burning a spiral diagnosing your environment.}}
- {{**Hard limits.** What this environment structurally *cannot* do — not "hasn't yet," but can't. An agent that doesn't know a limit will try, fail, and report a defect that isn't one.}}
<!--
Shape:
- Facts, not preferences. This is what IS, not what you'd like.
- The two entries that earn their keep most are the last two — quirks-already-handled and
  hard-limits. Both exist to stop an agent from misreading the environment as the product.
- If you run in more than one environment (a container and a host, say), each gets its own
  stack file. One file describing two machines is a file describing neither.
-->