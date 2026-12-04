# AGENTS.md

## General Project Structure

- submodules are in vendor/
- Raw data are not stored in this project or any submodule
- Processed data for diagrams etc. are tracked in the thesis-data submodule at https://github.com/noahjutz-2026-wise/thesis-data
- Bibliography keys are stored in the thesis-literature submodule at https://github.com/noahjutz-2026-wise/thesis-literature. The files tracked here are auto-generated and therefore may not be changed.

## Typst project Structure

- /src is the root
- Only "absoulte" paths relative to /src are used

## Agent Workflow

- To avoid clashing with user, always use your own branch agent-* in the repo and submodules
