---
name: working-with-larger-tasks
description: Plans and orchestrates large, long-horizon coding tasks across multiple subagents by mapping scope, building a dependency tree, and locking shared foundations before parallel work begins. Use this skill whenever a request spans multiple features, services, or subsystems, requires new shared APIs or schemas, or benefits from delegating work to subagents—even if the user does not explicitly ask for planning or orchestration. Do not use for isolated bug fixes, single-file edits, or small self-contained changes.
---

# Working with Larger Tasks

Decompose large tasks into a **dependency tree** before delegating. Build shared
foundations first, freeze their contracts, and fan out parallel subagents only
on independent branches with disjoint ownership.

## Workflow

### 1. Map Scope and Shared Surface

Before editing code or spawning subagents, inspect the codebase to identify:

- Every module, package, and boundary the task touches.
- **Shared elements** needed by more than one downstream change (new or modified
  APIs, types, schemas, shared utilities, state, config).
- **Independent leaves** that consume those elements without depending on each
  other.

### 2. Build a Tiered Dependency Tree

Group work into execution tiers from root to leaf. Keep the hierarchy shallow
and explicit:

```text
Tier 0 (Foundations — single owner, run first)
  └── Shared APIs, interfaces, schemas, core types
Tier 1 (Parallel branches — disjoint write scopes)
  ├── Feature A (consumes Tier 0)
  └── Feature B (consumes Tier 0)
Tier 2 (Integration — after Tier 1 lands)
  └── Cross-feature wiring, shared registration files, end-to-end tests
```

Assign every shared file or symbol **one owner** in the lowest tier that needs
it. Never split ownership of an unbuilt API across sibling subagents.

### 3. Lock Foundations Before Fan-Out

Finish Tier 0 before spawning dependent subagents. Either:

- Implement and verify the shared layer first, **or**
- Land concrete, typed interfaces or stubs and freeze their signatures so
  downstream subagents build against fixed contracts.

### 4. Delegate with Strict Boundaries

Spawn parallel subagents only for siblings whose parent tier is complete and
whose write scopes do not overlap. Give each subagent a tight brief:

- **Owns (read/write):** exact files or directories it may modify.
- **Consumes (read-only):** frozen contracts, types, or APIs from earlier tiers.
- **Done criteria:** specific tests, typechecks, or behavior to verify.
- **Escalation rule:** if a shared contract is missing or wrong, stop and report
  the gap to the parent rather than patching shared code.

### 5. Validate at Tier Boundaries

Verify compilation, types, and tests after each tier before starting the next.
When a subagent reports a contract gap, update the foundation once in the parent
(or its single owner) instead of relaying negotiation loops between subagents.

## Gotchas

- **Premature fan-out:** Spawning feature subagents before shared APIs exist
  causes duplicate helpers, incompatible types, and parent-subagent thrashing
  over ownership.
- **Hidden shared files:** Barrel exports, route registries, and central config
  files cause merge conflicts across parallel branches. Keep them owned by the
  parent or defer edits to the integration tier.
- **Over-specifying leaves:** Lock the hierarchy and shared contracts up front,
  not internal leaf implementation details.
