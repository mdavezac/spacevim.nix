---
name: protocol-review
description: Review code changes visually with source-linked, diff-aware PlantUML sequence diagrams. Use to explain changes along an endpoint-to-agent-to-response flow, including happy paths, errors, retries, timeouts, cancellation, streaming, and service interactions. This is a source-based review, not runtime tracing.
---

# Protocol change review

Review the code changes against a base revision and produce PlantUML sequence diagrams explaining their behavioral effect along a bounded flow.

## Establish scope

Use the user's invocation to identify:

- Base revision or branch.
- Entrypoint, such as an endpoint or function.
- Exit points, such as an HTTP response, final stream event, error response, cancellation, or background handoff.

If essential scope is missing and cannot be established unambiguously from context, ask before generating the diagrams. State the chosen comparison and whether it includes committed, staged, or unstaged changes. Preserve the user's working tree and index.

## Analyze the change

- Read the Git diff and enough surrounding code, callers, and callees to connect the entrypoint to the exit points.
- Follow relevant calls, agent invocations, tool calls, service messages, and response handling.
- Identify changed branch conditions, retries, exception handling, timeouts, cancellation, and response construction.
- Include unchanged participants and interactions only where necessary to understand the changes.
- Distinguish behavior supported by the code from assumptions. Explicitly flag unresolved dynamic dispatch or missing context.
- Do not run the application or imply any path has been executed. Local diagram rendering and syntax validation are allowed.

## Diagram requirements

- Produce valid PlantUML in `.puml` files.
- Show the resulting flow, annotated to distinguish ADDED, CHANGED, REMOVED, and unchanged interactions. Use explicit labels as well as colours, and include a legend.
- Represent removed interactions in clearly labelled notes at the relevant point; do not depict them as still executing. In a before diagram, show them as part of the base behavior.
- Use `alt` / `else` for meaningful success and error branches, `opt` for optional behavior, `loop` for retries, and `par` only for actual concurrency.
- Label branches with concrete conditions, exception types, or status codes where available.
- Make each relevant terminal outcome explicit, including responses, stream termination, cancellation, or background handoff.
- Distinguish returned error values from raised exceptions, and synchronous responses from asynchronous messages.
- Attach source references in `file_path:line_number` format to changed interactions and conditions, using notes where needed. For removed code, identify references as belonging to the base revision.
- Keep the diagram at the protocol level: show meaningful interactions rather than every internal helper call.
- Split into an overview and focused diagrams if one diagram would be hard to read.
- If a single annotated diagram cannot clearly explain a substantial restructuring, produce before and after diagrams instead, with consistent participant names and ordering.

## Deliverables

1. PlantUML files in the user's requested location, or an appropriate existing artifact directory. If neither exists, ask where to put them.
2. Rendered SVG files if a local renderer is available. Never send code or diagrams to a remote rendering service. If rendering is unavailable or fails, say so rather than claiming validation.
3. A concise summary of behavioral changes, with source references.
4. Ambiguities or affected paths that could not be fully established from the code.

Before finishing, cross-check the diagrams against the diff: every meaningful behavioral change within scope should be represented, and every changed interaction shown should be supported by the code. Report the output paths and rendering status.
