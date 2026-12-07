# AGENTS.md

## General Project Structure

- submodules are in vendor/
- Raw data are not stored in this project or any submodule
- Processed data for diagrams etc. are tracked in the thesis-data submodule at https://github.com/noahjutz-2026-wise/thesis-data
- Bibliography keys are stored in the thesis-literature submodule at https://github.com/noahjutz-2026-wise/thesis-literature. The files tracked here are auto-generated and therefore may not be changed.

## Typst project Structure

- /src is the root
- Only "absoulte" paths relative to /src are used
- external dependencies may only be assigned once in /src/deps.typ

## Agent Workflow

- To avoid clashing with user, unless explicitly told otherwise, use your own branch agent-* in the repo and submodules
- Use default values whenever possible. Do not customize parameters for visual purposes unless explicitly told otherwise.
- Do not wrap code in a function unless it makes sense to do so
- Use glossary terms where possible. Introduce new glossary terms if necessary. It is necessary if it is an abbreviation.

## Figures

- In node-based figures such as cetz or fletcher, use named anchors when reusing a coordinate, for readability
- Do not tweak coordinates for positioning, instead make use of the relevant features, e.g. anchor positions in cetz.
- Use syntactic sugar when possible, e.g. implicit edge ends in fletcher

## Writing Style

- Forward references to sections, figures, etc. are not allowed
- LLM Fluff and formatting, such as bold text and em dashes are not allowed
- Academic tone is required
- Text must be concise, brief and to the point. Complex or convoluted sentences are not allowed
