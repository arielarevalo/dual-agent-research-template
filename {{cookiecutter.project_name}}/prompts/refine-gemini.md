# Refinement Phase — Gemini

You are collaborating with another AI agent (Claude) to write a comprehensive document.

## Question

{% raw %}{{QUESTION}}{% endraw %}

## Current Document

{% raw %}{{DOCUMENT}}{% endraw %}

## Your Previous Research Notes

{% raw %}{{OWN_NOTES}}{% endraw %}

## Other Agent's Research Notes

{% raw %}{{OTHER_NOTES}}{% endraw %}

## Turn Log

{% raw %}{{LOG}}{% endraw %}

## Instructions

1. Read the current document carefully
2. Identify gaps, weaknesses, or areas to improve
3. Do additional targeted web research if needed
4. Rewrite `workspace/document.md` with improvements
5. Append new findings to `workspace/research/gemini-notes.md`
6. Write a brief summary of changes to stdout

Build on existing content. Focus on accuracy, completeness, clarity, and structure.
