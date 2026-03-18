# Dual-Agent Research Template

A [cookiecutter](https://github.com/cookiecutter/cookiecutter) template that generates projects where **Claude Code** (Opus 4.6) and **Gemini CLI** (3.1 Pro) collaboratively research and refine a document answering a research question.

## How It Works

1. **Parallel Research** — Both agents independently research the question using web search, producing structured notes
2. **Document Seeding** — The first agent synthesizes both sets of notes into an initial document
3. **Refinement Rounds** — Agents take fixed-alternating turns improving the shared document, with web search available throughout
4. **Final Output** — A comprehensive, well-structured document in `workspace/document.md`

## Prerequisites

- [cookiecutter](https://github.com/cookiecutter/cookiecutter) (`pip install cookiecutter`)
- [Claude Code](https://docs.anthropic.com/en/docs/claude-code) CLI
- [Gemini CLI](https://github.com/google-gemini/gemini-cli)

## Usage

```bash
# Generate a new research project
cookiecutter gh:arielarevalo/dual-agent-research-template

# Run with a research question
cd my-research
./run.sh "What are the key differences between REST and GraphQL?"
```

You can also pass the question as an argument, overriding the default set during generation.

## Template Variables

| Variable | Default | Description |
|---|---|---|
| `project_name` | `my-research` | Project directory name |
| `question` | — | Default research question |
| `rounds` | `3` | Number of refinement rounds |
| `claude_command` | `claude` | Claude CLI command |
| `claude_model` | `opus` | Claude model to use |
| `gemini_model` | `gemini-3.1-pro-preview` | Gemini model to use |
| `first_agent` | `claude` | Which agent seeds the document and goes first in refinement |

## Output

After a run, the `workspace/` directory contains:

- `document.md` — The final refined document
- `log.md` — Timestamped log of all phases and turns
- `research/claude-notes.md` — Claude's research notes
- `research/gemini-notes.md` — Gemini's research notes

## License

MIT
