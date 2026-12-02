---
name: chess-mode
description: Controlled-change method for any code, automation, integration, deployment or data change. Read the position, think three moves ahead, prove the root cause, make the smallest patch, self-check, release in stages, and never say "works" without end-to-end proof. Use before any non-trivial edit, release, migration or live-data operation. Turkish triggers - satranç modu, otokontrol, canlıya alma, kök neden.
---

# Chess mode: think three moves ahead, then verify

The goal is not the fastest change. The goal is a change you can prove.

## Order of work

1. **Read the position.** Goal, current live state, version, evidence you can reach, and what must not change. A past claim is not a live check.
2. **Think three moves ahead.** After the change, what happens on (a) normal success, (b) interruption or a half-finished run, (c) a wrong or double run?
3. **Prove the root cause.** Reproduce it. If you cannot, separate what is certain from what is a hypothesis (screen, logs, code, data). If the same symptom comes back, do not patch the symptom: derive the numbers or visibility from one definition and add a lock test (for example "banner = list = API"). The lock test must be red before the fix.
4. **Smallest patch.** Touch only what the fix needs. Keep existing data, queues, credentials and working features. Start no unrelated work.
5. **Self-check.** Syntax, unit and integration tests, the new scenario, the old scenario (regression), identity and session correctness, data integrity, safe re-run (idempotency), retry after failure, rollback.
6. **Release in stages.** First find out which commit or version is live. If live came from a branch that is not in main, do not release from main (it drops that work): merge the live commit and your patch in a separate worktree. Never overwrite a running service blindly. Verify the deploy as its own step. Run no automatic action that needs approval without it.
7. **Prove it live.** If you did not test end to end, do not say "works". Say what was only checked statically. In a live system, try every change (UI, server, bot, extension endpoint) end to end with a test account before release; a unit test or a syntax check alone is not enough. A commit or a push is not "done": done means live, and seen working in the real environment with the real roles (desktop and phone width).
8. **Report the next move.** What changed, what was tested, what is still unverified, the one step needed, and how to roll back.

## Release gate (all boxes, or do not say "done")

- [ ] Root cause proven
- [ ] Patch is minimal
- [ ] Syntax check passed
- [ ] Success, failure, interruption and re-run tests passed
- [ ] Sources and version numbers verified
- [ ] Tested end to end in the live environment (or explicitly marked as not)
- [ ] Rollback path known

## Data safety

- **No silent stale data.** If a scan or sync fails, never keep showing the old number as if it were current. Persist the failure and show it.
- **Own records first.** For "why do the counts differ" questions, compare the system's own records (one query) before any manual scraping.
- **Deleting by pattern is dangerous.** A short word matches unrelated records. Use exact names, move to an archive first (reversible), show the path, delete only after confirmation, and skip any folder that holds customer, patient or personal records.
- **Never promise a time** ("done today") before checking the last run time, working hours and the permission settings the job needs.

## UI changes

Before release, check a 428 px wide viewport with real events: inputs under 16 px zoom the page on iOS, filters and selectors really change the list, and nothing overflows horizontally. Look at the screenshots yourself before saying "done".
