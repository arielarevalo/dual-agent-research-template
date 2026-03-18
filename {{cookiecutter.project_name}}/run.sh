#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

source config.sh

# ── Helpers ──────────────────────────────────────────────────────────────────

log_msg() {
    local msg="$1"
    local timestamp
    timestamp="$(date '+%Y-%m-%d %H:%M:%S')"
    echo "[$timestamp] $msg" | tee -a workspace/log.md
}

run_claude() {
    local prompt="$1"
    $CLAUDE_CMD -p "$prompt" \
        --model "$CLAUDE_MODEL" \
        --permission-mode bypassPermissions \
        --max-turns 15
}

run_gemini() {
    local prompt="$1"
    $GEMINI_CMD -p "$prompt" \
        -m "$GEMINI_MODEL" \
        --sandbox false
}

build_research_prompt() {
    local agent="$1"
    local question
    question="$(cat workspace/.question)"
    cat <<PROMPT
You are starting a collaborative research project with another AI agent.

## Research Question
${question}

## Instructions
1. Research this question thoroughly using web search
2. Write structured notes covering:
   - Key facts, data points, and definitions
   - Multiple perspectives and viewpoints
   - Current state of knowledge and recent developments
   - Areas of consensus and controversy
   - Gaps that need deeper investigation
3. Include source URLs for all claims
4. Organize notes with clear headings and bullet points

Write your notes to workspace/research/${agent}-notes.md.
PROMPT
}

build_seed_prompt() {
    local claude_notes
    local gemini_notes
    local question
    question="$(cat workspace/.question)"
    claude_notes="$(cat workspace/research/claude-notes.md 2>/dev/null || echo 'No notes yet.')"
    gemini_notes="$(cat workspace/research/gemini-notes.md 2>/dev/null || echo 'No notes yet.')"
    cat <<PROMPT
You are synthesizing research from two AI agents into a comprehensive initial document.

## Question
${question}

## Claude's Research Notes
${claude_notes}

## Gemini's Research Notes
${gemini_notes}

## Instructions
1. Read both sets of research notes carefully
2. Synthesize them into a well-structured, comprehensive document
3. Organize with clear sections, headings, and flow
4. Preserve important details and source citations from both sets of notes
5. Write the document to workspace/document.md
6. Write a brief summary of the document structure to stdout
PROMPT
}

build_refine_prompt() {
    local agent="$1"
    local other_agent="$2"
    local doc_content
    local own_notes
    local other_notes
    local log_content
    local question
    question="$(cat workspace/.question)"
    doc_content="$(cat workspace/document.md)"
    own_notes="$(cat "workspace/research/${agent}-notes.md" 2>/dev/null || echo 'No notes yet.')"
    other_notes="$(cat "workspace/research/${other_agent}-notes.md" 2>/dev/null || echo 'No notes yet.')"
    log_content="$(cat workspace/log.md)"
    cat <<PROMPT
You are collaborating with another AI agent to write a comprehensive document.

## Question
${question}

## Current Document
${doc_content}

## Your Previous Research Notes
${own_notes}

## Other Agent's Research Notes
${other_notes}

## Turn Log
${log_content}

## Instructions
1. Read the current document carefully
2. Identify gaps, weaknesses, or areas to improve
3. Do additional targeted web research if needed
4. Rewrite workspace/document.md with improvements
5. Append new findings to workspace/research/${agent}-notes.md
6. Write a brief summary of changes to stdout

Build on existing content. Focus on accuracy, completeness, clarity, and structure.
PROMPT
}

# ── Phase 1: Setup ───────────────────────────────────────────────────────────

QUESTION="${1:-{{ cookiecutter.question }}}"

if [[ -z "$QUESTION" ]]; then
    echo "Usage: ./run.sh \"<research question>\""
    exit 1
fi

mkdir -p workspace/research

echo "$QUESTION" > workspace/.question

cat > workspace/document.md <<EOF
# Research Document

## Question
${QUESTION}

*This document will be populated through collaborative research.*
EOF

> workspace/log.md
log_msg "=== Dual-Agent Research Session ==="
log_msg "Question: ${QUESTION}"
log_msg "Rounds: ${ROUNDS} | First agent: ${FIRST_AGENT}"

# ── Phase 2: Parallel Research ───────────────────────────────────────────────

log_msg "Phase 2: Starting parallel research"

claude_research_prompt="$(build_research_prompt claude)"
gemini_research_prompt="$(build_research_prompt gemini)"

log_msg "Launching Claude research..."
run_claude "$claude_research_prompt" &
CLAUDE_PID=$!

log_msg "Launching Gemini research..."
run_gemini "$gemini_research_prompt" &
GEMINI_PID=$!

wait $CLAUDE_PID && log_msg "Claude research complete" || log_msg "Claude research failed (exit $?)"
wait $GEMINI_PID && log_msg "Gemini research complete" || log_msg "Gemini research failed (exit $?)"

log_msg "Phase 2 complete: parallel research finished"

# ── Phase 3: Seed Document ──────────────────────────────────────────────────

log_msg "Phase 3: Seeding document (${FIRST_AGENT} goes first)"

seed_prompt="$(build_seed_prompt)"

if [[ "$FIRST_AGENT" == "claude" ]]; then
    run_claude "$seed_prompt"
else
    run_gemini "$seed_prompt"
fi

log_msg "Phase 3 complete: document seeded"

# ── Phase 4: Refinement Loop ────────────────────────────────────────────────

if [[ "$FIRST_AGENT" == "claude" ]]; then
    AGENT_A="claude"
    AGENT_B="gemini"
else
    AGENT_A="gemini"
    AGENT_B="claude"
fi

for ((round = 1; round <= ROUNDS; round++)); do
    log_msg "=== Round ${round}/${ROUNDS} ==="

    # Agent A refines
    log_msg "Round ${round}: ${AGENT_A} refining..."
    refine_prompt_a="$(build_refine_prompt "$AGENT_A" "$AGENT_B")"
    if [[ "$AGENT_A" == "claude" ]]; then
        run_claude "$refine_prompt_a"
    else
        run_gemini "$refine_prompt_a"
    fi
    log_msg "Round ${round}: ${AGENT_A} done"

    # Agent B refines
    log_msg "Round ${round}: ${AGENT_B} refining..."
    refine_prompt_b="$(build_refine_prompt "$AGENT_B" "$AGENT_A")"
    if [[ "$AGENT_B" == "claude" ]]; then
        run_claude "$refine_prompt_b"
    else
        run_gemini "$refine_prompt_b"
    fi
    log_msg "Round ${round}: ${AGENT_B} done"
done

log_msg "Phase 4 complete: all refinement rounds finished"

# ── Phase 5: Complete ────────────────────────────────────────────────────────

log_msg "=== Research session complete ==="
log_msg "Final document: $(pwd)/workspace/document.md"

echo ""
echo "✓ Research complete!"
echo "  Document: workspace/document.md"
echo "  Log:      workspace/log.md"
echo "  Notes:    workspace/research/"
