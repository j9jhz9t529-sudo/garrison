---
name: token-economy
description: Keep token use and latency low. Right-size the model, avoid agents for small work, read files in parts, load tool schemas and connectors on demand, and move bulk work out of the conversation. Use at the start of any task that could pull in a lot of context, spawn agents, or run long. Turkish triggers - token ekonomisi, hız, çok yavaşsın.
---

# Token economy

## Spend the right amount
- **Small task: no heavy model, no plan, no agent.** Do it directly. In practice every sub-agent costs on the order of 100 to 350 thousand tokens, and hand-offs are slow.
- **No process skills for small work.** Brainstorming and planning skills are for new features and new projects only.
- **Measure before changing the rules.** Look at step time and token share per model first. Slowness usually comes from hand-offs and extra steps, not from the model.

## Use the cheap tool for the job
- **Research and "where is X / how does Y work":** use the cheap read-only scout (`iz-surucu`, Haiku). Do not start a general-purpose agent: it inherits the expensive main model.
- **The scout cannot write.** For cheap bulk read-and-write jobs use `kalfa` with the Haiku model.
- **Delegate only** independent parallel pieces (three at most, never two writers on one file) or work that would bloat the main context.

## Read less
- Never read a big file whole. Find the place with grep or a file search, then read with offset and limit.
- Do not repeat a check you already did. Keep values you looked up once (window handles, URLs) instead of fetching again.
- Put long outputs in a file and bring back a short summary.
- Look in memory and the project notes ("known traps") before researching again. If you researched the same thing twice, write the result down so a third time is not needed.

## Load on demand
- **Tool schemas:** fetch only the tools you need, by exact name, in one search call.
- **Connectors and MCP servers:** keep the ones you rarely use switched off. Switch one on when the task touches it, and off again afterwards. Do not install new servers for a one-off job.

## Bulk and long jobs
- **Bulk browser work:** do not call a tool once per item. Run a loop inside the page, keep progress in local storage, and poll once a minute.
- **Long jobs:** in the first message state the time estimate, the side effects and the speed-up path (for example a parallel uploader). A speed-up suggested only after the user complains is too late.
- **While the user is slow to answer,** prepare the next step (the next sign-in page, the next app flow) instead of waiting.
