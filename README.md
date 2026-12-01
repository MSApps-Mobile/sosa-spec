# SOSA™ — Supervised Orchestrated Secured Agents

**An open governance framework for production-grade autonomous AI agents.**

Platform-agnostic. Works with Claude, OpenAI, LangChain, CrewAI, AutoGen, or any agent system.

---

## Why SOSA

AI agents are shipping to production without governance standards. Bug bounties find vulnerabilities after deployment. SOSA prevents them architecturally — before the agent ever runs.

Every agent framework gives you tools to *build* agents. None of them tell you how to *govern* them.

SOSA fills that gap.

## The Four Pillars

### 1. Supervised
Agents operate under graduated supervision policies. Low-impact tasks run autonomously; high-stakes actions require human approval. A trust gradient lets consistently successful agents earn expanded autonomy over time.

### 2. Orchestrated
Structured coordination through DAG execution — not ad-hoc messaging. Orchestration demands efficiency: bloated context, redundant tools, and wasted tokens are orchestration failures, not just performance issues.

### 3. Secured
Security is layered across every level. Credentials never hardcoded. Declared capability sets. Prompt injection scanning. Pinned dependency versions. Audit logging. Principle of least privilege.

### 4. Agents
Agents are formally defined as tuples **A = (R, T, M, P)**:
- **R**: Role specification — what the agent does and doesn't do
- **T**: Tool manifest — declared tool access with boundaries
- **M**: Memory model — context store with defined scope
- **P**: Planning policy — how the agent decides what to do next
## Execution Model: Plan → Act → Verify

Every agent operation follows a three-phase loop:

1. **Plan** — Assess resource costs, define success criteria, check permissions
2. **Act** — Execute with logging, enforce escalation thresholds
3. **Verify** — Evaluate against success criteria, measure efficiency, audit trail

## Compliance Levels

| Level | Name | Requirements |
|-------|------|-------------|
| L1 | Basic | Role spec, pinned dependencies, no hardcoded secrets |
| L2 | Standard | L1 + injection scanning, audit logging, capability declaration, token efficiency |
| L3 | Full | L2 + approval gates, structured execution loops, trust gradient, system-wide auditing |

## Platform Integrations

| Platform | Integration Point |
|----------|------------------|
| Claude Code / Cowork | Plugin hooks, skill manifests, MCP tools |
| OpenAI Agents SDK | Guardrails wrapper, lifecycle hooks |
| OpenAI AgentKit | Connector Registry governance layer |
| LangChain / LangGraph | Chain callbacks, tool permission layer |
| CrewAI | Agent role validation, task approval gates |
| AutoGen | Message filter, human-in-the-loop enforcement |

## Quick Start

```bash
# Audit an existing agent against SOSA
./scripts/sosa-audit.sh /path/to/your/agent

# Lint a plugin/skill for compliance
./scripts/sosa-lint.sh /path/to/your/plugin
```
## Reference Implementation

[OpsAgent](https://github.com/MSApps-Mobile/claude-plugins) by MSApps — 18+ production agent types running under SOSA governance since early 2025.

## Documentation

- [Full Specification](docs/SPECIFICATION.md) — Complete SOSA v1.0 spec
- [Enforcement Guide](docs/ENFORCEMENT.md) — CI/CD, local, and human review enforcement
- [Whitepaper](https://github.com/MSApps-Mobile/claude-plugins/blob/main/docs/sosa-whitepaper.pdf) — Extended technical paper

## License

MIT — use it, fork it, build on it.

## Author

Created by [Michal Shatz](https://linkedin.com/in/michalshatz) / [MSApps](https://msapps.mobi)

Part of the [OpsAgent](https://www.linkedin.com/company/opsagent) project.
