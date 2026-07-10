# Repository Guidelines

## Project Structure & Module Organization

This is a macOS automation framework centered on the Akai MPK Mini MK3. Treat it as a pad-and-knob control surface; piano keys and performance controls must not trigger automation. Keep input devices, application logic, and actions separate so future controllers can reuse the same behavior.

- `hammerspoon/`: Lua modules loaded by Hammerspoon. Avoid a giant `init.lua`; split behavior into `midi.lua`, `router.lua`, `logic.lua`, app modules such as `vscode.lua`, `finder.lua`, and shared `utils.lua`.
- `logic/`: reusable app logic.
- `scripts/`: executable setup, maintenance, or automation helpers.
- `profiles/`: app, shell, MIDI, and machine profile configuration.
- `assets/`: images, icons, templates, and static support files.
- `docs/`: architecture notes, roadmap decisions, and setup references.

## Architecture Principles

Treat controllers as dumb input devices. MIDI notes, CC values, and pitch bend messages describe physical controls only; never hardcode app behavior into MIDI handlers. Use `Input Device -> Router -> Context -> Logic -> Action`.

Use exact allowlists for pad notes and knob CCs. Do not route generic `noteOn` or `noteOff` events, because piano keys and pads both use note messages. Put app-specific mapping decisions in the router or profile layer.

## Build, Test, and Development Commands

There is no project-wide build system yet. Use focused checks:

- `git status --short`: review local changes before committing.
- `luac -p hammerspoon/init.lua`: syntax-check the Hammerspoon entrypoint.
- `luac -p hammerspoon/<module>.lua`: syntax-check one Lua module.
- `sh -n scripts/<name>.sh`: syntax-check POSIX shell scripts.

## Coding Style & Naming Conventions

Use Lua for Hammerspoon automation. Prefer clean functions, descriptive names, small modules, and comments explaining why. Avoid magic numbers; place constants in `hammerspoon/constants.lua`.

Use two spaces for Lua and shell continuation indentation. Use lowercase, hyphenated names for scripts and docs, such as `scripts/bootstrap-macos.sh`. Use lowercase, underscored names for Lua modules, such as `window_manager.lua`.

## Documentation Standards

Every durable module should document purpose, dependencies, inputs, outputs, an example, and likely extensions. Keep architecture-wide decisions in `docs/`.

## Testing Guidelines

Add tests or validation scripts next to the area they cover. Name smoke tests clearly, for example `scripts/test-midi-routing.sh`. For controller changes, record MIDI input, active app, expected action, and actual action.

## Commit & Pull Request Guidelines

This repository has no commit history yet, so use concise, imperative messages such as `Add Hammerspoon window layout module`.

Pull requests should include a summary, affected directories, validation performed, and screenshots or recordings for visible UI behavior.

## Security & Configuration Tips

Do not commit secrets, tokens, private hostnames, or credentials. Document required environment variable names without values.
