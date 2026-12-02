# Garrison

A small model hierarchy for [Claude Code](https://claude.com/claude-code). Keep your main session on a mid-size model, push cheap scanning to Haiku, and call the strongest model only when something is really stuck. The goal is lower token cost and faster turns.

## What you get

Three subagents:

| Agent | Model | Use it for |
|---|---|---|
| `usta` | Opus | Crisis solver: a bug the main session failed to fix in two tries, a live outage, anything touching data, identity, payments or security. Works from a narrow brief. |
| `kalfa` | Sonnet (or Haiku for bulk mechanical work) | Independent parallel pieces and large batch jobs that would bloat the main context: simple edits, tests, data conversion. |
| `iz-surucu` | Haiku | Read-only scout: "where is X / how does Y work" across many files. Cannot modify anything. |

Suggested split of your workload: Sonnet ~70%, Opus ~15%, Haiku ~10%, a planning model ~5%.

## Install

In Claude Code:

```
/plugin marketplace add j9jhz9t529-sudo/garrison
/plugin install garrison@garrison
```

Then ask for them by name, or let the main session delegate:

```
Use iz-surucu to find where the session token is validated.
```

## Notes

- The agent prompts are written in Turkish; the behaviour is language-neutral and you can edit `garrison/agents/*.md` freely.
- `usta` and `kalfa` mention two optional skills (`satranc-otokontrol`, `karpathy-guidelines`). If you do not have them, the agents simply carry on without them; remove the lines if you prefer.
- Subagents run with the tools their file declares (`iz-surucu` is limited to Read, Grep, Glob, Bash).

## License

MIT

---

# Garrison (Türkçe)

Claude Code için küçük bir model hiyerarşisi: ana oturum orta boy modelde kalır, tarama işi Haiku'ya gider, en güçlü model yalnız gerçekten takılınca çağrılır. Amaç: daha az token, daha hızlı tur.

- `usta` (Opus): kriz çözücü; ana oturumun iki denemede çözemediği sorun, canlı arıza, veri/kimlik/ödeme/güvenlik riski.
- `kalfa` (Sonnet; toplu mekanik işte Haiku): bağımsız paralel parçalar ve ana bağlamı şişirecek toplu işler.
- `iz-surucu` (Haiku): salt-okunur keşif; "X nerede, nasıl çalışıyor" soruları. Dosya değiştirmez.

Kurulum için yukarıdaki iki `/plugin` komutunu Claude Code'da çalıştır.
