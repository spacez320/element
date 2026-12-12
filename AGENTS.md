# Agent Instructions for Element

## Architecture & Supervision
- **Application Lifecycle**: `Element` is the application module. Its supervisor starts:
  - `Element.File` (Registry): Used for naming and looking up `Element.File` agents.
  - `Element.FileSupervisor` (DynamicSupervisor): Used to start `Element.File` agents on-demand.
- **Agent Identity**: `Element.File` agents are registered in the `Element.File` registry using the pattern: 
  `{:via, Registry, {Element.File, file_path}}`.
- **Dynamic Agents**: Always start agents via `DynamicSupervisor.start_child(Element.FileSupervisor, ...)` rather than calling `Agent.start_link` directly to ensure they are supervised.

## CLI & Parsing (Optimus)
- **Entry Point**: `Element.CLI.main/1` is the escript entry point.
- **Pattern Matching Pitfall**: When handling results from `Optimus.parse/2`, **always** match specific subcommands (e.g., `{:ok, [:run], result}`) *before* general subcommand patterns (e.g., `{:ok, path, result}`). Failing to do so causes subcommands to be caught by the generic handler and fail to execute.

## Development & Testing
- **Test CLI**: Use `mix run -e "Element.CLI.main(['run'])"` to simulate command-line execution.
- **Registry Check**: To verify an agent is running, check its availability via `Element.File.get({:via, Registry, {Element.File, "path/to/file"}}).`

## OpenCode Configuration
- **Permissions**: `opencode.json` is configured to `ask` for all `edit` actions. Expect a prompt before any file writes or edits are applied.
