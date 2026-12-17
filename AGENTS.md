# AGENTS.md

## Usage

- The project must be possible to compile using only the mise tools using the README instructions

### General Project Structure

- submodules are in vendor/
- Raw data are not stored in this project or any submodule
- Processed data for diagrams etc. are tracked in the thesis-data submodule at https://github.com/noahjutz-2026-wise/thesis-data
- Bibliography keys are stored in the thesis-literature submodule at https://github.com/noahjutz-2026-wise/thesis-literature. The files tracked here are auto-generated and therefore may not be changed.

## Code Style

- Use default values whenever possible. Do not customize parameters for visual purposes unless explicitly told otherwise.
- Do not change spacing, insets, text size, rule weights or other styling parameters to fit content. Adjust the content or the layout instead, and keep the defaults.
- Do not wrap code in a function unless it makes sense to do so
- Never use dashes in typst identifiers (functions, variables, labels, file names, etc.) Always use snake case.
- Use glossary terms where possible. Introduce new glossary terms if necessary. It is necessary if it is an abbreviation or not a real word, used more than once or twice. It is not necessary if it is a common abbreviation in computer science or in general, e.g. GPU, XML.
- Never use the glossary :long or :both variants, except for in headings, where it should always be :long. Use :an, :pl, etc. as necessary
- Reference labels are grouped into: Figure (`fig:`), Table (`tbl:`), section (`sec:`), bibliography (no prefix; derived from auto-generated sources.yaml, always uncapitalized), glossary (no prefix; always capitalized)
- No dangling labels: every label must be referenced from the text. An unreferenced label is removed, not left in place, since labels also drive numbering.

### Typst project Structure

- /src is the root
- Only "absoulte" paths relative to /src are used
- external dependencies may only be assigned once in /src/deps.typ

### Figures

- In node-based figures such as cetz or fletcher, use named anchors when reusing a coordinate, for readability
- Do not tweak coordinates for positioning, instead make use of the relevant features, e.g. anchor positions in cetz.
- Use syntactic sugar when possible, e.g. implicit edge ends in fletcher
- When a figure shows several parts, use the subfigure setup of the template, one figure with its own caption and label per part, rather than a grid of bare images with text labels.

## Writing Style

- Forward references to sections, figures, equations etc. are not allowed. Exception: References to the appendix, and references in the introduction of a top level chapter, which may name the sections it contains
- No table or figure shall be left unreferenced.
- Equations shall be left unreferenced only if they immediately follow the sentence describing them.
- LLM Fluff and formatting, such as bold text and em dashes are not allowed
- Academic tone is required
- Text must be concise, brief and to the point. Complex or convoluted sentences are not allowed
- Bullet points are not used in the thesis body unless explicitly requested; everything is prose
- Backticks / raw code should be used as sparingly as possible. It should almost exclusively be reserved for figures, tables and lists.
- Version and dependency details belong in footnotes attached to the claim they support, never inline
- Implementation details that justify a decision and distract from the main text usually belong in a footnote
- Negative statements or non-statements, such as "we contributed no code to that project", "default values were used", etc. are not allowed, unless they have an express purpose
- Never narrate development activity. Installing, inspecting, patching, repairing or running a component for a stretch of time describes the author's actions, not the subject, and reads as a project report. State what the artifact is and what was established with it.
- The author's own notes, forks and repositories are the author's material, not sources: never cite them, name them, or attribute them to another project.
- Pointers that only say where something else is written, such as "the methodology chapter gives the reason for the change" or "this is discussed above", are non-statements and are not allowed. Either the reason is stated where the reader needs it, or the sentence is dropped.
- When citing a publication along with a name (e.g. mjlab, MuJoCo, CoACD), it shall only be cited once, the first time the name is introduced, immediately after the name. It shall not be cited each time it appears.
- Use mathematically infallible and consistent notation. For example, never write a vector as a matrix. Use a row vector with a transpose only where space is short.
- When adding or rewriting text, always use the humanizer skill (https://github.com/blader/humanizer).
- Contractions such as "isn't", "doesn't", "won't" are not allowed and must be written out fully.

## Agent Workflow

- To avoid clashing with user, unless explicitly told otherwise, if the task is large, use your own branch agent-* in the repo and submodules
- A known issue in the text that cannot immediately be resolved gets a TODO footnote at the point where a reader meets it. The todo list alone is not a place to park an open problem.

### Incremental interactive writing workflow

- Maintain files that are not checked into git to persist workflow status and context.
- Keep track of a structured todo list in order to stay on topic without diverging from the central goals, even when the user is not making explicit instructions
- Keep an extremely concise summary of the entire thesis in text form up to date, in order to make sure the general flow makes sense, and to prevent duplicates, out of order sections, dangling sections, or outdated contents.
- Summarize changes in each conversation turn in a succinct way that does not repeat the wording produced in the thesis.
- Verify statements against code in thesis-practice. Avoid making up untrue statements. Clarify with user if unsure
- When editing sections, if the previous version did not fully satisfy the requirements in this document (code style, writing style, etc.), touch them up in place

### Notes from interactive writing sessions

- Reconcile the todo list and the files after each turn: mark finished items done, delete superseded files.
- Do not silently change unrelated sections from the current task. Such destructive actions should be highlighted in the chat, not just hidden within the change summary.
- Unless explicitly asked, do not add more TODO stubs in interactive writing sessions
- Check the rendered page, not only the compile log. Layout faults such as clipped images, rules cutting through text and orphaned headers are invisible until the page is looked at.
- Summarize the changes of each turn as a table, never as prose: one row per change, with the chapter or location, the problem and the solution, in the fewest words that identify them.
- Open each summary with the todo list row it works on and up to five keywords naming the subject.
