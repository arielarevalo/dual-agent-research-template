# {{ cookiecutter.project_name }}

Dual-agent research project. Claude and Gemini collaborate to research and refine a document.

## Structure

- `workspace/document.md` — the shared document being refined
- `workspace/research/` — per-agent research notes
- `workspace/log.md` — timestamped turn log
- `prompts/` — reference prompt templates

## Rules for Agents

1. **Always write your output to the specified file** — `workspace/document.md` for refinements, `workspace/research/{agent}-notes.md` for research
2. **Build on existing content** — do not discard prior work without justification
3. **Cite sources** — include URLs for claims from web research
4. **Be constructive** — identify gaps and fill them rather than criticizing
5. **Stay on topic** — focus on the research question
