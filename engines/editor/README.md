# Editor engine

This Rails engine is the new home of the Code Editor site (`editor.raspberrypi.org`).
The site is being migrated here from
[`editor-standalone`](https://github.com/RaspberryPiFoundation/editor-standalone),
where it is a client-side React app that talks to this repo's API.

## Migration approach

- **Migrate bit by bit.** Each page, or each separate piece of functionality, gets its own PR.
- **Keep behaviour, HTML and CSS the same** as `editor-standalone` unless there is a
  reason to change them.
- **Render on the server.** Pages are Rails controllers and views that use this app's
  models and domain operations directly, rather than React calling the API.

## How it fits together

- The engine is served only on the host in `EDITOR_HOST_URL`. The host app's own
  routes are not served on that host.
- Pages use the editor layout, which has the RPF global nav and the footer.
- Log in uses `rpi_auth`, like the admin site. Its setup hook picks the Hydra client by
  host: `Editor::AuthSetup` uses the same client, scope and brand as `editor-standalone`
  (`EDITOR_HYDRA_CLIENT_ID`), and `AdminAuthSetup` is used on other hosts. The engine has its own `/logout` so that users return to
  the editor host.
- Styles come from the [`design_system_rails`](https://github.com/RaspberryPiFoundation/design-system/tree/main/gems/rails)
  gem plus the engine's CSS in `app/assets/stylesheets/editor/`. That CSS is
  converted from `editor-standalone`'s SCSS so that no Sass build is needed.
  Each BEM block has its own file named after the block (e.g. `.back-button` is in
  `back-button.css`), so that components can be shared between pages. Import new
  files in `editor/application.css`.
- Specs live in the main suite under `spec/requests/editor/`, with browser specs in
  `spec/system/editor/`. Browser specs use the web component at
  `TEST_EDITOR_WEB_COMPONENT_URL` if set, otherwise `EDITOR_WEB_COMPONENT_URL`.
- To run it locally, set the variables in `.env.example` and open <http://editor.localhost:3009>.

## Source in `editor-standalone`

Editor-specific code is in `apps/editor/`, and code shared with Code Classroom is in
`src/`. The routes to migrate are defined in
`apps/editor/src/components/AppRoutes/EditorAppRoutes.jsx`:

| Route | Component |
| --- | --- |
| `/:locale` | `LandingPage` |
| `/:locale/login` | `UserTypeLogin` |
| `/:locale/projects` | `ProjectIndex` |
| `/:locale/projects/:identifier` | `ProjectComponentLoader` |
| `/:locale/embed/viewer/:identifier` | `EmbeddedViewer` |
| `/:locale/education` | `EducationLandingPage` |
| `/:locale/error`, unmatched paths | `UnableToAccess` |
| `/:locale/{school,schools,invitations,lesson,create-account-info}/*` | Redirect to Code Classroom |
| `/projects/:identifier` | Redirect to `/:locale/projects/:identifier` |
| `/auth/*` | Login callbacks |
