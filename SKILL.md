# SKILL.md - Agent Decision Explainer

**Version:** 1.0
**Author:** Orosha
**License:** MIT

---

## What This Skill Does

Agent Decision Explainer turns raw agent traces and metrics into **human-readable explanations** of agent behavior. It answers the question: *"Why did my agent do that?"*

### Key Capabilities

- **Trace to Narrative:** Convert execution traces into step-by-step stories
- **Bottleneck Attribution:** Identify which steps caused delays or token spikes
- **Instruction Impact:** Analyze how AGENTS.md content affects decisions
- **Suggestion Generation:** Recommend AGENTS.md improvements

## How It Works

```
┌─────────────────────────────────────────────────────────┐
│               INPUT LAYER                              │
├─────────────────────────────────────────────────────────┤
│  • Execution trace (JSON / log)                      │
│  • Performance metrics (time, tokens, success)        │
│  • AGENTS.md (current + previous)                    │
└─────────────────────────────────────────────────────────┘
                         ↓
┌─────────────────────────────────────────────────────────┐
│            ANALYSIS LAYER                             │
├─────────────────────────────────────────────────────────┤
│  • Build decision graph                               │
│  • Attribute metrics to steps                          │
│  • Detect anomalies                                  │
│  • Correlate with instructions                        │
└─────────────────────────────────────────────────────────┘
                         ↓
┌─────────────────────────────────────────────────────────┐
│            EXPLANATION LAYER                           │
├─────────────────────────────────────────────────────────┤
│  • Step-by-step narrative                             │
│  • Bottleneck identification                          │
│  • Instruction impact analysis                         │
│  • AGENTS.md recommendations                         │
└─────────────────────────────────────────────────────────┘
```

## Installation

```bash
# Copy to your workspace
cp -r agent-decision-explainer ~/.openclaw/workspace/skills/

# Make executable
chmod +x ~/.openclaw/workspace/skills/agent-decision-explainer/explain.sh
```

## Usage

### Basic explanation
```bash
./explain.sh --trace trace.json --metrics metrics.json
```

### With AGENTS.md analysis
```bash
./explain.sh --trace trace.json --metrics metrics.json --agents-md AGENTS.md
```

### Output format
```bash
./explain.sh --trace trace.json --format markdown --output decision-insight.md
```

## Trace Schema

### Minimal trace format
```json
{
  "steps": [
    {
      "id": 1,
      "action": "tool_call",
      "tool": "search_web",
      "input": {"query": "..."},
      "output": {...},
      "duration_ms": 620,
      "tokens": 1240
    }
  ],
  "summary": {
    "total_duration_ms": 4500,
    "total_tokens": 8900,
    "success": true
  }
}
```

## Output Example

```markdown
# Agent Decision Explanation

## Decision Narrative

1. **Start** - Agent initialized with task: "Find information about..."
2. **Step 1** - Checked local memory → not found (duration: 45ms, tokens: 120)
3. **Step 2** - Invoked `search_web` → found results (duration: 620ms, tokens: 1240)
4. **Step 3** - Analyzed results → extracted key points (duration: 340ms, tokens: 890)
5. **Step 4** - Generated response → complete (duration: 280ms, tokens: 670)

## Bottleneck Analysis

| Step | Duration | Tokens | Issue |
|------|----------|--------|-------|
| Step 2 (search_web) | 620ms | 1,240 | High token cost, slow |

## Instruction Impact

**Finding:** Step 2 would not have been needed if AGENTS.md contained:
> "For known entities, check local memory first before web search"

**Recommendation:** Add local-memory-first pattern to AGENTS.md

## Suggested AGENTS.md Diff

```diff
+ ## Tool Usage Pattern
+ 
+ 1. Check local memory for known entities
+ 2. Only use web_search for unknown topics
+ 3. Cache results when appropriate
```
```

## Integration

This skill works best with:
- **Agent Observability Dashboard:** Provides traces and metrics
- **Agentic Learning Loop:** Provides performance baselines
- **AgentPrism:** Visualizes decision graphs

## Philosophy

> "Observability tells you *what* happened. Explainer tells you *why*."

## Contributing

This skill is part of the Orosha agent ecosystem. Contributions welcome!

---

## License

MIT License - See LICENSE file for details.
