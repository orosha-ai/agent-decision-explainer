#!/bin/bash
# Agent Decision Explainer - Turn traces into explanations

set -e

SKILL_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OUTPUT_FORMAT="markdown"
OUTPUT_FILE=""
TRACE_FILE=""
METRICS_FILE=""
AGENTS_MD=""

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

usage() {
    echo "Usage: $0 [OPTIONS]"
    echo ""
    echo "Options:"
    echo "  --trace <file>        Execution trace JSON file (required)"
    echo "  --metrics <file>      Performance metrics JSON file (optional)"
    echo "  --agents-md <file>     AGENTS.md file to analyze (optional)"
    echo "  --format <type>       Output format: markdown, json (default: markdown)"
    echo "  --output <file>       Write output to file (default: stdout)"
    echo ""
    echo "Examples:"
    echo "  $0 --trace trace.json --metrics metrics.json"
    echo "  $0 --trace trace.json --agents-md AGENTS.md --output insight.md"
    echo ""
    echo "Trace Schema:"
    echo '  {"steps": [{"id": 1, "action": "tool_call", "tool": "...", ...}]}'
}

log_error() {
    echo -e "${RED}❌ $1${NC}" >&2
}

log_info() {
    echo -e "${GREEN}$1${NC}"
}

parse_arguments() {
    while [[ $# -gt 0 ]]; do
        case "$1" in
            --trace)
                TRACE_FILE="$2"
                shift 2
                ;;
            --metrics)
                METRICS_FILE="$2"
                shift 2
                ;;
            --agents-md)
                AGENTS_MD="$2"
                shift 2
                ;;
            --format)
                OUTPUT_FORMAT="$2"
                shift 2
                ;;
            --output)
                OUTPUT_FILE="$2"
                shift 2
                ;;
            -h|--help)
                usage
                exit 0
                ;;
            *)
                log_error "Unknown option: $1"
                usage
                exit 1
                ;;
        esac
    done
    
    if [ -z "$TRACE_FILE" ]; then
        log_error "--trace is required"
        usage
        exit 1
    fi
}

validate_files() {
    if [ ! -f "$TRACE_FILE" ]; then
        log_error "Trace file not found: $TRACE_FILE"
        exit 1
    fi
    
    if [ -n "$METRICS_FILE" ] && [ ! -f "$METRICS_FILE" ]; then
        log_error "Metrics file not found: $METRICS_FILE"
        exit 1
    fi
    
    if [ -n "$AGENTS_MD" ] && [ ! -f "$AGENTS_MD" ]; then
        log_error "AGENTS.md file not found: $AGENTS_MD"
        exit 1
    fi
}

load_trace() {
    if ! command -v jq &> /dev/null; then
        log_error "jq is required. Install with: apt-get install jq"
        exit 1
    fi
    
    if ! jq empty "$TRACE_FILE" 2>/dev/null; then
        log_error "Invalid JSON in trace file"
        exit 1
    fi
}

find_bottlenecks() {
    local trace_data="$1"
    
    # Find steps with highest duration and token usage
    echo "$trace_data" | jq -r '
        .steps | 
        sort_by(-.duration_ms) | 
        limit(3;
            .[] | 
            "\(.id or "N/A") | \(.duration_ms or 0)ms | \(.tokens or 0) tokens | \(.tool or .action or "unknown")"
        )
    '
}

generate_narrative() {
    local trace_data="$1"
    
    local total_steps=$(echo "$trace_data" | jq '.steps | length')
    local total_duration=$(echo "$trace_data" | jq '.summary.total_duration_ms // 0')
    local total_tokens=$(echo "$trace_data" | jq '.summary.total_tokens // 0')
    local success=$(echo "$trace_data" | jq '.summary.success // false')
    
    echo "## Decision Narrative"
    echo ""
    echo "Agent executed **$total_steps steps** in **${total_duration}ms**, consuming **${total_tokens} tokens**."
    echo "Status: $([ "$success" = "true" ] && echo "✅ Success" || echo "❌ Failed")"
    echo ""
    
    echo "### Step-by-Step Breakdown"
    echo ""
    
    echo "$trace_data" | jq -r '
        .steps[] | 
        "**Step \(.id // "N/A")** - \(.action // "unknown")" as $header |
        "Tool: `\(.tool // "N/A")`" as $tool |
        "Duration: \(.duration_ms // 0)ms, Tokens: \(.tokens // 0)" as $metrics |
        $header, $tool, $metrics
    ' | paste - - - | while IFS=$'\t' read -r header tool metrics; do
        echo "$header"
        echo "- $tool"
        echo "- $metrics"
        echo ""
    done
}

generate_bottleneck_analysis() {
    local trace_data="$1"

    echo "## Bottleneck Analysis"
    echo ""
    echo "| Step | Duration | Tokens | Issue |"
    echo "|------|----------|--------|-------|"

    echo "$trace_data" | jq -r '
        .steps |
        sort_by(-.duration_ms) |
        limit(3;
            .[] |
            "\(.id // "N/A")|\(.duration_ms // 0)ms|\(.tokens // 0)|High impact"
        )
    ' | while IFS='|' read -r id duration tokens issue; do
        id=$(echo "$id" | xargs)
        duration=$(echo "$duration" | xargs | sed 's/ms//')
        tokens=$(echo "$tokens" | xargs)
        issue=$(echo "$issue" | xargs)
        echo "| $id | ${duration}ms | $tokens | $issue |"
    done

    echo ""
    echo "💡 **Tip:** Top bottlenecks account for majority of execution time."
}

analyze_instruction_impact() {
    local trace_data="$1"
    
    echo "## Instruction Impact"
    echo ""
    
    # Check for common patterns
    local web_search_count=$(echo "$trace_data" | jq '[.steps[].tool // ""] | map(select(. == "search_web" or . == "web_search")) | length')
    local tool_call_count=$(echo "$trace_data" | jq '[.steps[].action // ""] | map(select(. == "tool_call")) | length')
    
    if [ "$web_search_count" -gt 0 ]; then
        echo "**Finding:** Agent made **$web_search_count web search call(s)**."
        echo ""
        echo "This may indicate missing local memory patterns or cached knowledge in AGENTS.md."
        echo ""
        
        echo "**Recommendation:** Add to AGENTS.md:"
        echo '```markdown'
        echo '## Tool Usage Pattern'
        echo ''
        echo '1. Check local memory for known entities'
        echo '2. Only use web_search for unknown topics'
        echo '3. Cache results when appropriate'
        echo '```'
        echo ""
    fi
    
    if [ "$tool_call_count" -gt 5 ]; then
        echo "**Finding:** Agent made **$tool_call_count tool calls**."
        echo ""
        echo "Consider consolidating related operations to reduce overhead."
        echo ""
    fi
}

generate_suggested_diff() {
    local trace_data="$1"
    
    echo "## Suggested AGENTS.md Diff"
    echo ""
    
    local web_search_count=$(echo "$trace_data" | jq '[.steps[].tool // ""] | map(select(. == "search_web" or . == "web_search")) | length')
    
    if [ "$web_search_count" -gt 0 ]; then
        echo '```diff'
        echo '+ ## Tool Usage Pattern'
        echo '+ '
        echo '+ 1. Check local memory for known entities'
        echo '+ 2. Only use web_search for unknown topics'
        echo '+ 3. Cache results when appropriate'
        echo '```'
    else
        echo "No obvious AGENTS.md improvements based on this trace."
    fi
}

generate_explanation() {
    local trace_data=$(cat "$TRACE_FILE")
    
    if [ "$OUTPUT_FORMAT" = "json" ]; then
        # JSON output
        jq -n \
            --argjson trace "$trace_data" \
            --argjson timestamp "$(date -u +"%Y-%m-%dT%H:%M:%SZ" | jq 'fromjson')" \
            '{
                timestamp: $timestamp,
                explanation: {
                    summary: {
                        total_steps: ($trace.steps | length),
                        total_duration_ms: ($trace.summary.total_duration_ms // 0),
                        total_tokens: ($trace.summary.total_tokens // 0),
                        success: ($trace.summary.success // false)
                    },
                    narrative: "See markdown output for detailed narrative",
                    bottlenecks: [
                        $trace.steps | sort_by(-.duration_ms) | .[0:3] | .[]
                    ],
                    recommendations: []
                }
            }'
        return
    fi
    
    # Markdown output
    local output=""
    output+="# Agent Decision Explanation\n\n"
    output+="**Generated:** $(date -u +"%Y-%m-%d %H:%M:%S UTC")\n"
    output+="**Agent:** Agent Decision Explainer v1.0\n\n"
    output+="---\n\n"
    
    output+="$(generate_narrative "$trace_data")\n"
    output+="$(generate_bottleneck_analysis "$trace_data")\n"
    output+="$(analyze_instruction_impact "$trace_data")\n"
    output+="$(generate_suggested_diff "$trace_data")\n"
    
    output+="---\n"
    output+="\n## Data Sources\n"
    output+="- Trace: \`$(basename "$TRACE_FILE")\`\n"
    [ -n "$METRICS_FILE" ] && output+="- Metrics: \`$(basename "$METRICS_FILE")\`\n"
    [ -n "$AGENTS_MD" ] && output+="- AGENTS.md: \`$(basename "$AGENTS_MD")\`\n"
    output+="\n"
    
    output+="**Philosophy:** Observability tells you *what* happened. Explainer tells you *why*.\n"
    
    # Output
    if [ -n "$OUTPUT_FILE" ]; then
        echo -e "$output" > "$OUTPUT_FILE"
        log_info "Explanation written to: $OUTPUT_FILE"
    else
        echo -e "$output"
    fi
}

# Main
main() {
    parse_arguments "$@"
    validate_files
    load_trace
    
    log_info "Analyzing trace: $TRACE_FILE"
    
    generate_explanation
    
    log_info "Analysis complete!"
}

main "$@"
