# Interaction Between Rule Files and Hooks

**Purpose:** Maps the precise relationship between rule files and governance hooks — which steering produces which hooks, how changes in one affect the other, and how they work together at runtime.

---

## The Relationship

```
RULE FILE (the source of truth)
    │
    ├── AI session READS it directly (advisory enforcement)
    │
    └── AI-GCE (Governance & Compliance Engine) DERIVES hooks from it (automated enforcement)
            │
            └── HOOK fires on IDE events (blocking/advisory enforcement)
```

```mermaid
flowchart TD
    S["Rule file (source of truth)"] --> R["AI session reads it directly<br/>(advisory enforcement)"]
    S --> D["AI-GCE derives hooks from it<br/>(automated enforcement)"]
    D --> H["Hook fires on IDE events<br/>(blocking/advisory enforcement)"]
```

**Dual enforcement:** Steering works TWO ways simultaneously:
1. **Direct** — AI reads steering at session start, follows rules
2. **Derived** — AI-GCE generates hooks that enforce automatically

---

## Steering-to-Hook Mapping

| Rule File | Derived Hooks | Event Type |
|--------------|---------------|-----------|
| `naming-conventions.md` | `naming-enforcement.json` | fileCreated, fileEdited |
| `api-standards.md` | `api-contract-check.json`, `api-versioning-check.json` | fileEdited (routes/controllers) |
| `security-rules.md` | `secrets-detection.json`, `input-validation-check.json` | preToolUse (write) |
| `session-governance.md` | `session-discipline.json` | promptSubmit |
| `module-structure.md` | `module-boundary-check.json`, `dependency-direction.json` | fileEdited (source files) |
| `testing-strategy.md` | `test-companion-check.json` | fileCreated (source files) |
| `role-isolation.md` | `segregation-check.json` | preToolUse (shell — git push) |
| `project-governance.md` | `pre-pr-checklist.json` | preToolUse (shell — git push) |
| `logging-observability.md` | (no hook — advisory only via steering) | — |
| `error-handling.md` | (no hook — advisory only via steering) | — |

**Not all steering generates hooks.** Some steering is advisory-only (AI follows it when read, but no automated check fires). Hooks are generated only when enforcement is automatable and binary.

---

## How Changes Propagate

### Steering Edited → Hooks Updated

```
1. Developer edits rules/api-standards.md
   (adds: "All responses MUST include request-id header")

2. AI-GCE re-derivation triggered (manual or signal-based)

3. AI-GCE reads updated api-standards.md

4. api-contract-check.json regenerated:
   - Prompt now includes new rule about request-id header
   - Hook fires on same events as before (no event change)

5. Next time a route file is edited:
   - Hook fires → AI checks for request-id header compliance
```

```mermaid
sequenceDiagram
    participant Dev as Developer
    participant Steer as api-standards.md
    participant GCE as AI-GCE
    participant Hook as api-contract-check.json

    Dev->>Steer: Edit: add "responses MUST include request-id header"
    Dev->>GCE: Trigger re-derivation (manual or signal)
    GCE->>Steer: Read updated content
    GCE->>Hook: Regenerate (new rule in prompt, same events)
    Note over Hook: Next route file edit: hook checks<br/>for request-id header compliance
```

### Steering Deleted → Hooks Orphaned

```
1. multi-tenancy.md deleted (architecture no longer includes tenancy)

2. AI-GCE re-derivation runs

3. Hooks derived from multi-tenancy.md flagged as orphaned:
   - tenant-isolation-check.json → status: deprecated
   - Hook stops firing

4. Audit report shows: "1 orphaned hook (source removed)"

5. Human confirms removal → hook file deleted
```

```mermaid
flowchart TD
    A["multi-tenancy.md deleted<br/>(architecture no longer includes tenancy)"] --> B["AI-GCE re-derivation runs"]
    B --> C["Hooks derived from it flagged orphaned<br/>tenant-isolation-check.json -> deprecated"]
    C --> D["Audit report: '1 orphaned hook (source removed)'"]
    D --> E["Human confirms removal -> hook file deleted"]
```

### New Steering Added → New Hooks Created

```
1. Team creates rules/performance-budgets.md (new file)

2. AI-GCE re-derivation triggered

3. New hooks derived:
   - bundle-size-check.json (fires on build output)
   - response-time-check.json (fires on API handler files)

4. New hooks assigned to Tier 3 (performance = advanced governance)

5. If team is at Tier 3 → hooks active immediately
   If team is at Tier 1-2 → hooks dormant until tier graduation
```

```mermaid
flowchart TD
    A["Team creates performance-budgets.md (new file)"] --> B["AI-GCE re-derivation triggered"]
    B --> C["New hooks derived:<br/>bundle-size-check.json, response-time-check.json"]
    C --> D["Assigned to Tier 3<br/>(performance = advanced governance)"]
    D --> E{"Team's current tier?"}
    E -->|"Tier 3"| F["Hooks active immediately"]
    E -->|"Tier 1-2"| G["Hooks dormant until tier graduation"]
```

---

## Runtime Interaction

During a developer's session, steering and hooks interact:

```
Developer opens API route file
    │
    ├── Steering: AI reads api-standards.md (knows the rules contextually)
    │   └── AI's responses naturally follow API conventions
    │
    └── Hook: api-contract-check.json fires (fileEdited event)
        └── Hook prompt: "Verify this endpoint has OpenAPI spec entry"
            └── AI checks → either passes silently or warns developer
```

```mermaid
flowchart TD
    Open["Developer opens an API route file"] --> Steer["Steering: AI reads api-standards.md<br/>follows API conventions by default"]
    Open --> Hook["Hook: api-contract-check.json fires<br/>(fileEdited event)"]
    Hook --> Prompt["Prompt: 'Verify this endpoint<br/>has an OpenAPI spec entry'"]
    Prompt --> Result["AI checks: passes silently, or warns the developer"]
```

**Both fire independently.** Steering shapes the AI's DEFAULT behavior. Hooks add EXPLICIT verification on top. A well-steered AI might never trigger a hook violation (steering prevented it). Hooks catch what steering missed.

---

## When They Disagree

| Scenario | What Happens | Resolution |
|----------|-------------|-----------|
| Steering says "MUST use kebab-case" but hook checks PascalCase | Hook is derived incorrectly | Fix: re-derive hook from current steering |
| Steering updated but hook not re-derived | Hook enforces OLD rule | Fix: trigger re-derivation |
| Hook fires but steering doesn't mention the rule | Hook was manually created (not derived) | Acceptable — manual hooks complement derived ones |
| Custom block in steering contradicts generated hook | Custom steering takes precedence | Human-authored > generated (resolve conflict in next re-derivation) |

---

## Related Documents

| Document | Location |
|----------|----------|
| How Hook Generation Works | [`knowledge_docs/HOW_HOOK_GENERATION_WORKS.md`](HOW_HOOK_GENERATION_WORKS.md) |
| How Rule File Loading Works | [`knowledge_docs/HOW_STEERING_FILE_LOADING_WORKS.md`](HOW_STEERING_FILE_LOADING_WORKS.md) |
| Anatomy of a Hook | [`knowledge_docs/ANATOMY_OF_A_HOOK.md`](ANATOMY_OF_A_HOOK.md) |
| Anatomy of a Rule File | [`knowledge_docs/ANATOMY_OF_A_STEERING_FILE.md`](ANATOMY_OF_A_STEERING_FILE.md) |
| When to Trigger Re-Derivation | [`knowledge_docs/WHEN_TO_TRIGGER_REDERIVATION.md`](WHEN_TO_TRIGGER_REDERIVATION.md) |

*Knowledge Document | Created: 2026-06-12 | Updated: 2026-06-13 | Author: [Mohammad Maheri](https://www.linkedin.com/in/mohammad-maheri-8399565b)*
