> **架构来源与实际实现边界（L4 / as-of，2026-10-31 整理）**：本文件包含历史概念/候选合同，不等于 `main` 已实现的全部功能或今天的任务顺序。当前模块 As-is 需核 [Project View](../../governance/project-view.md)及 Godot 源码，产品已批准范围核 [SRS](../product/game-design/REQUIREMENTS.md)；旧“引擎待选/PR Draft/下一个开发任务”不再派单。Host/Canon/Save、权利与年龄等实质约束仍须遵守。

# Host Game + Optional Agent Integration Boundary

Status: **target logical boundary, not code or selected technology**.

## Agreed conceptual model (2026-10-09): Host + Agent + Integration

See [Intelligence Integration Model](intelligent-integration-model.md) for the **owner-agreed conceptual core** and its two applications: **system assistant** (application-level binding) and **world character** (entity-level binding). The shared upstream model is `agent-systems.host-first-embedded-agents` → `integration-model.md`. **Integration/Binding is the central design question**, not Character Card/World Info/model provider.

Two directions plus continuity define the essential boundaries:
- **Host → Agent / cognition**: what the bound identity may observe, know and remember;
- **Agent → Host / action/effect**: what the identity may say/propose/request, and what Host actually validates/applies;
- **Identity/continuity**: private memory ownership, lifetime and session isolation.

Whole-system vs scoped-object integration use the **same conceptual mechanism**; broad scope is not unrestricted knowledge or permission. Character is a domain entity, Agent is an intelligence capability bound to an identity; one need not imply the other. This new conceptual decision narrows the interpretation of the earlier NPC-only diagram below; it **does not authorize a generic runtime or select implementation stack**.

## Ownership

```text
            Player / UI / real-time game
                      │
              Game Host System
      world facts · rules · gameplay · save · legal actions
                      │
       optional Game Agent Adapter / Harness
       role/identity · context · hooks · tools · limits
                      │
             Agent Runtime (replaceable)
             model API / local / compatible agent
                      │
             NPC response or proposal
                      │
       Game validates and applies accepted action
```

- **Host:** one authority for item ownership, NPC state, relationships, inventories, events, scene effects, story progression and saved game truth.
- **Agent Adapter / Game Harness:** maps specific NPC roles and current task into a scoped observation, visible memory, available world actions, tool permissions, call budget and result protocol. Does not own a second world or direct database access.
- **Agent:** uses model inference when activated, generates responses or typed proposals. Prompt identity never grants authority.
- **Action Gate:** executes only actions already defined by game rules; checks current state, constraints and permissions; returns authoritative outcome. A forbidden or inconsistent request is rejected rather than made true by speech.

## Activation

Base game must play without running an Agent if that remains the chosen product contract. AI activation requires player intent and explicit terms/cost visibility. Only activate on defined dialogue or event hooks. Bound retries, calls, tokens, concurrency, latency and spend. Preserve key secrecy and platform/provider content rules.

## Relationship to existing source

- `kingwangking/ai-character-runtime`: separate bounded-local technical experiment (memory, Provider, proposals and durable recovery), **not** the host and not a default dependency. Review selective reuse against mature Agent frameworks only when product needs are demonstrated.
- `kingwangking/personal-assets`: shared candidate `agent-systems.host-first-embedded-agents` (Host First · AI Embedded · Domain Adapted) for routed design guidance, not project-state authority.
- Operational stress-test Harness from the old Runtime is **not** the Game Agent Harness.

## Future architectural work

First write a playable slice and engine decision; then discover existing engine-native commands/events/context APIs; only then implement the smallest game-specific Agent adapter. Do not erect a generic plugin/service infrastructure ahead of gameplay.
