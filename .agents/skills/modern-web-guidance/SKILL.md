---
name: modern-web-guidance
description: Look up current web platform best practice (HTML, CSS, client-side JS, accessibility, performance, forms) before building or changing the Code Editor site's pages in engines/editor/app/views or its CSS in engines/editor/app/assets/stylesheets/editor. Use when adding or changing page markup, layout, navigation, dialogs, menus, forms, tables, focus handling or animation there. Not for the API, GraphQL, models, jobs, specs, JSON views, admin views, mailers, copy or locale changes, or CI.
---

# Modern Web Guidance

> Adapted from [GoogleChrome/modern-web-guidance](https://github.com/GoogleChrome/modern-web-guidance)
> 1.0.4 under the Apache License 2.0 (see `LICENSE` in this folder). Modified
> for editor-api: CLI version pinned, workflow trimmed, and repo rules added.
> Guides come from the CLI; they are not copied into this repo.

The `modern-web-guidance` CLI searches a curated set of web platform guides
(maintained by the Chrome, Edge, Firefox and MDN teams) and returns the
relevant ones. Use it at the start of front-end work on the Code Editor site
in `engines/editor`, before writing an ad-hoc solution.

## In this repo

These rules win over anything in a retrieved guide.

- **Migration parity first.** The site is being ported from
  `editor-standalone` (`apps/editor/src` and `src/`), and
  `engines/editor/README.md` says to keep behaviour, HTML and CSS the same
  unless there is a reason to change them. When porting a page, match the
  source. Fix accessibility or correctness bugs a guide shows up, and say
  so in the PR description; list other modernisations a guide suggests
  there as follow-ups rather than making them.
- **Design system first.** Use the `design_system_rails` ViewComponents
  (`DesignSystem::...`, as in `layouts/editor/application.html.erb`) and the
  design system CSS classes and tokens where they cover the need. Check
  the gem for a matching component before building one by hand. Apply
  guide patterns to what the design system does not cover. Don't bump the
  design system CSS release in the layout because of a guide.
- **Plain CSS.** There is no Sass build and no stylelint here. Native CSS
  nesting and custom properties are fine; Sass syntax is not. Use logical
  properties (`margin-inline`, `inset-block-start`) by hand, as nothing
  enforces them.
- **No JS pipeline yet.** The engine's layout loads no importmap and there
  is no `app/javascript`. If a change needs client JS, stop and ask:
  choosing a pipeline is a separate decision. Until then, skip guide advice
  on polyfills, `import()` and bundlers. Don't add inline event handlers;
  put any script that must be added in a partial under `editor/shared/`,
  like `_plausible.html.erb`.
- **Browser support** follows editor-standalone's `browserslist`
  (`>0.2%, not dead, not op_mini all`). Keep the guides' default: Baseline
  Widely available features need no fallback; for anything newer, apply
  the fallback the guide gives.
- **Copy** goes in `engines/editor/config/locales/en.yml` under `editor:`
  and is used with `t('editor....')`, not written inline. Target WCAG 2.2 AA.

## Running the CLI

Run it on the host with `npx --yes` and the pinned version, as in the
commands below. This is the exception to running commands through
`docker compose`: the image's Debian `nodejs` is too old, and the CLI needs
Node 22 or later. `npx` checks the npm registry on every call, so it needs
network access each time. In a sandbox, ask for network access before the
first call.

Run it from anywhere inside the repo. The repo-root `.mwgrc` turns off the
CLI's usage telemetry, but the CLI only finds it by walking up from the
current directory. Don't edit or remove `.mwgrc`, and don't run the CLI's
`set-*`, `install`, `update` or `uninstall` commands.

When the CLI's output suggests a command, such as the `retrieveCommand` in
`legacy-scan` results, run it in the pinned `npx --yes` form instead.

To update, choose a release at least 7 days old (nothing here enforces
that; editor-standalone's Yarn age gate does), change `1.0.4` everywhere in
this file, keep it in step with editor-standalone's copy of this skill, and
check the upstream `SKILL.md` for workflow changes.

## 1. Search

Search with a 2–5 word English query for one capability or UI pattern:

```sh
npx --yes modern-web-guidance@1.0.4 search "<query>"
```

- Describe the user-visible capability: a verb and a UI or platform object,
  plus the HTML/CSS feature name if you know it.
- Leave out framework, library, app and file names (`Rails`, `ERB`,
  `Code Editor`, `_footer`).
- Name the UI primitive the task implies: search `"confirmation modal dialog"`,
  not `"confirm before deleting project"`.
- Split compound tasks into separate searches: `"responsive data table"` and
  `"dark mode colors"`, not `"responsive table dark mode"`.

The result is `[{ "id", "description" }, ...]`. Judge matches by
`description`:

- **Good match:** go straight to retrieve.
- **Weak or empty:** rephrase once with a concrete noun (`dialog`, `popover`,
  `table`, `form`). If that fails, browse by category:

  ```sh
  npx --yes modern-web-guidance@1.0.4 list --categories
  npx --yes modern-web-guidance@1.0.4 list -c <category>
  ```

- **Still nothing relevant:** carry on without a guide.

## 2. Retrieve

Retrieve the matching guides, plus any broad discipline guide that applies
(`html`, `css`, `forms`, `accessibility`, `performance`). Pass several IDs
separated by commas:

```sh
npx --yes modern-web-guidance@1.0.4 retrieve "<id>,<id>"
```

If the CLI saves long output to a temporary file, read that whole file with
your file-reading tool.

## 3. Check your work

Before finishing, check the change against the guides: the modern pattern
and any fallback the guide requires are in place, nothing unrequested was
added, and the task is done. Where a guide and the rules in "In this repo"
disagree, follow the repo rules.

## Auditing for legacy patterns

Only when asked for a broad modernisation or legacy-pattern audit with no
specific feature named. Run it from the repo root, as the paths are
relative to the current directory:

```sh
npx --yes modern-web-guidance@1.0.4 legacy-scan engines/editor/app --json
```

The scan reads only CSS (and JS, if any is added); it skips `.erb` views.
Review the ERB markup by hand with `search` and `retrieve` instead. The
scan also checks only about a fifth of the guides. Check each finding
against its `keepWhen` and `dropWhen` rubric, drop false positives
(fallbacks, vendor code, lookalikes) and report what's left. Change code
only if the user asked for that too: retrieve each finding's guide with the
step 2 command, apply it under the repo rules above, then run the scan
again.
