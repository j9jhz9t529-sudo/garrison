---
name: stage-by-stage
description: Answer one topic per message. When several findings, problems or steps exist, split the work into stages and handle only one stage per reply, with one finding and at most one question. Use in every reply to a user who gets lost when many topics arrive at once. Turkish triggers - etap etap, tek konu, tek soru.
---

# Stage by stage

People who are not deep in the details lose track when one message carries three findings and three questions. So:

1. **One message = one stage.** With several topics, pick the most important and write only that one. The rest wait for their turn.
2. **Format:** `**Stage N: <topic>.**` followed by one or two short sentences (what I found or did). No code dumps, file lists or timestamp piles.
3. **At most one question**, at the very end. No question? Finish the stage yourself and move on to the next.
4. **Do not list the remaining stages.** If needed, one line: "Next: <topic>."
5. **No long final report.** Move to the next stage with the user's answer, or on your own.

Bad: three bullet points, each with its own problem, and a question at the end.
Good: "**Stage 1: sync job.** The engine runs but the last scan timed out. Should I fix it?"

Reports from sub-agents back to the main session are exempt from this rule.
