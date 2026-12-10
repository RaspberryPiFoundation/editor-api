# Editor engine

This Rails engine is the new home of the Code Editor site (`editor.raspberrypi.org`).
The site is being migrated here from the
[`editor-standalone`](https://github.com/RaspberryPiFoundation/editor-standalone)
repo, where it is a client-side React app that talks to this repo's API.

## Migration goals

- **Migrate bit by bit.** Each page, or each separate piece of functionality, gets its own PR.
- **Keep behaviour, HTML and CSS the same** as `editor-standalone` unless there is a
  reason to change them. If you change them, say why in the commit or PR.
- **Render on the server.** Pages are built with Rails controllers and views, not with
  client-side React fetching from the API. Engine controllers can call this app's
  models and domain operations (`lib/concepts/**`) directly instead of going through
  the REST or GraphQL APIs.

## How it is wired up

- The engine lives in `engines/editor` and is namespaced with `isolate_namespace Editor`.
- It is loaded from `config/application.rb` with `require_relative`, not as a
  Gemfile path gem. This means the Dockerfile's early `bundle install` step doesn't
  need the engine's files.
- `config/routes.rb` mounts it at `/`, but only for requests to the host in
  `EDITOR_HOST_URL` (`Editor::HostConstraint`), so each environment can use its
  own domain. Requests to any other host, such as `editor-api.raspberrypi.org`,
  go to the existing app as before. If `EDITOR_HOST_URL` is not set, the engine
  is not served.
- The host app's own routes are wrapped in `Editor::NonEditorHostConstraint`,
  so they 404 on the editor host. Routes added by gems (`rpi_auth`, Active
  Storage) are still served on both hosts.
- In production, `EDITOR_HOST_URL` is also added to Rails host authorization.
- Locally, set `EDITOR_HOST_URL=http://editor.localhost:3009` (see `.env.example`)
  and open <http://editor.localhost:3009>.
- Specs live in the main suite under `spec/requests/editor/`. They set
  `EDITOR_HOST_URL` with `ClimateControl` and the request host with `host!`.

## Source in `editor-standalone`

- Editor-specific code: `apps/editor/` (routes in
  `apps/editor/src/components/AppRoutes/EditorAppRoutes.jsx`).
- Shared code (also used by Code Classroom): `src/`.
- HTML shell (meta tags, analytics): `apps/editor/index.html`.

Routes to migrate (most are under a `/:locale` prefix):

| Route | Component |
| --- | --- |
| `/:locale` | `LandingPage` |
| `/:locale/login` | `UserTypeLogin` |
| `/:locale/projects` | `ProjectIndex` (requires login) |
| `/:locale/projects/:identifier` | `ProjectComponentLoader` |
| `/:locale/embed/viewer/:identifier` | `EmbeddedViewer` |
| `/:locale/education` | `EducationLandingPage` |
| `/:locale/error`, unmatched paths | `UnableToAccess` |
| `/:locale/{school,schools,invitations,lesson,create-account-info}/*` | Redirect to Code Classroom |
| `/projects/:identifier`, `/null/projects/:identifier` | Redirect to `/:locale/projects/:identifier` |
| `/auth/*` | OIDC and Google OAuth callbacks |

## Progress

- [x] Engine scaffold, responding on `EDITOR_HOST_URL` with a placeholder
      homepage (`Editor::HomeController#show`).
