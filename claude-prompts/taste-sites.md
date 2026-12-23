# Optional Site Briefs for the Official Taste Skill

These are playbook prompts. Paste one when you want staged approval. Each calls the same publisher skill once, `taste-skill:design-taste-frontend`, which the Taste companion plugin provides. Neither needs a standalone Taste copy under `skills/`. Replace the bracketed fields with the details you have.

## New website

> Use the `taste-skill:design-taste-frontend` skill for a new site for [audience and product]. Follow the project's framework, brand and asset rights. Infer what you can from the project, flag assumptions and ask only for material unknowns. Show the brief and visual direction before implementation. Wait for my approval unless I already approved that direction. Then build within scope and follow the installed skill's own verification workflow, on trusted local HTML or a loopback URL only. Inspect desktop and mobile layouts, test the main action and the keyboard path into and back out of it, and report what you observed and any gaps. Keep publishing separate unless authorized.

## Redesign

> Use the `taste-skill:design-taste-frontend` skill to redesign [URL or project] for [goal]. Inspect the existing site first. Capture a baseline where safe. Preserve brand, factual copy, routes, anchors, metadata, forms, accessibility and working interactions unless I approve a change. Identify protected content and propose a direction before editing. Wait for my approval unless I already approved that direction. Use the live URL only for baseline inspection. Follow the installed skill's own verification workflow, on trusted local HTML or a loopback URL only. Compare the same states at matching desktop and mobile widths, check the affected interactions and keyboard focus, and report what you observed and any gaps. Do not submit live forms. Keep publishing separate unless authorized.

## Which verification applies

The installed skill decides, so follow its current guide. When checked on 2026-12-23:

- **Default, for new sites and redesigns:** the skill's `look.mjs` browser check. It captures the page at several sizes for you to inspect, and `--full` covers a complete site. It has no finish gate to pass.
- **Kit workflow, only for an existing build that already has the kit's gate armed, or when you ask for the kit:** the publisher's kit guide, with its `start.mjs`, `shoot.mjs`, and `gate.mjs` steps. A finish gate applies only here.

Neither check replaces trying the affected interactions yourself.
