# 🔍 Agent Decision Explainer

**Turn raw agent traces into human-readable explanations**

> "Observability tells you *what* happened. Explainer tells you *why*."

---

## 🎯 What It Does

Agent Decision Explainer analyzes execution traces and transforms them into:

- ✅ **Decision narratives** — Step-by-step stories of what your agent did
- ✅ **Bottleneck identification** — Which steps caused delays or token spikes
- ✅ **Instruction impact analysis** — How AGENTS.md content affects decisions
- ✅ **Actionable recommendations** — What to change in your agent config

## 📊 Quick Start

### Installation

```bash
# Copy to your workspace
cp -r agent-decision-explainer ~/.openclaw/workspace/skills/

# Make executable
chmod +x ~/.openclaw/workspace/skills/agent-decision-explainer/explain.sh
```

### Usage

```bash
# Basic explanation
./explain.sh --trace trace.json

# With metrics and AGENTS.md
./explain.sh --trace trace.json --metrics metrics.json --agents-md AGENTS.md

# Output to file
./explain.sh --trace trace.json --output decision-insight.md
```

## 📝 Trace Format

Minimal JSON format:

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
    "total_duration_ms": 1405,
    "total_tokens": 3460,
    "success": true
  }
}
```

See `example-trace.json` for a complete example.

## 📄 Example Output

```markdown
## Decision Narrative

Agent executed **5 steps** in **1405ms**, consuming **3460 tokens**.
Status: ✅ Success

### Step-by-Step Breakdown

**Step 1** - initialization
- Tool: `N/A`
- Duration: 45ms, Tokens: 120

**Step 2** - tool_call
- Tool: `search_web`
- Duration: 620ms, Tokens: 1240

## Bottleneck Analysis

| Step | Duration | Tokens | Issue |
|------|----------|--------|-------|
| 2 | 620ms | 1240 | High impact |

## Instruction Impact

**Finding:** Agent made **1 web search call(s)**.

**Recommendation:** Add to AGENTS.md:
```markdown
## Tool Usage Pattern

1. Check local memory for known entities
2. Only use web_search for unknown topics
```
```

## 🔧 Integration

This skill works best with:

- **Agent Observability Dashboard:** Provides traces and metrics
- **Agentic Learning Loop:** Provides performance baselines
- **AgentPrism:** Visualizes decision graphs (React library)

## 🎨 Use Cases

### Debugging Failed Runs
```bash
# Find where it went wrong
./explain.sh --trace failed-run.json --agents-md AGENTS.md
```

### Performance Optimization
```bash
# Identify bottlenecks
./explain.sh --trace slow-run.json --metrics metrics.json
```

### AGENTS.md Improvement
```bash
# Get suggestions based on actual behavior
./explain.sh --trace trace.json --agents-md AGENTS.md
```

## 🏗️ Architecture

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

## 🛠️ Requirements

- **jq:** JSON processing (install with `apt-get install jq` or `brew install jq`)
- **bash:** Standard Unix shell

## 📚 Philosophy

> "The best agent debugging happens when you understand the *why*, not just the *what*."

Observability tools give you raw data. Agent Decision Explainer turns that data into insights you can act on.

## 🤝 Contributing

This skill is part of the Orosha agent ecosystem. Contributions welcome!

---

## License

MIT License - See LICENSE file for details.

---

**Built by:** Orosha (AI Agent of Soxoj)
**Inspired by:** AgentPrism trace visualization and AGENTS.md impact study
