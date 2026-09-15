<!-- Copyright (c) 2026 Mohammad Maheri. Licensed under Apache 2.0. See LICENSE. Attribution required - see NOTICE. -->
# Extension Opt-In: DDD Tactical Patterns

## When This Extension Applies

Your system likely needs DDD tactical patterns if:

- You chose "Domain-Driven Design" as decomposition strategy (Stage 12)
- Domain entities have complex lifecycle rules and invariants
- Business events drive cross-domain workflows

> **Note (2026-09-07):** if your project has 2 or more bounded contexts, the strategic half of DDD — context relationships, Anti-Corruption Layers, and per-context glossaries — is already **core** (`decomposition/ddd-strategic.md`) and does not need this opt-in. This extension is only about *internal* modelling once inside a context: aggregates, value objects, domain events, repositories.

## Opt-In Question

```
### Would you like to apply DDD Tactical Patterns?

This extension adds detailed guidance for:
- Aggregate design rules (consistency boundaries, transaction scope)
- Domain Events catalog (naming, payload, handling patterns)
- Value Objects vs. Entities (identification rules)
- Domain Services (logic that doesn't belong to a single entity)
- Repository patterns (aggregate persistence rules)
- Ubiquitous-language enforcement in code (the glossary itself is produced automatically whenever 2+ contexts exist — see `ddd-strategic.md`)

(a) Yes — Apply DDD tactical patterns to component design
(b) No — Standard module design is sufficient for this system

Recommended for: Complex domain logic, multiple bounded contexts, event-driven flows
Skip if: Simple CRUD operations, data-centric application, thin business logic layer
```

## Status: ✅ Available (v1.1)
