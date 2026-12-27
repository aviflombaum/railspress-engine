# Changelog

All notable changes to RailsPress will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- **Streamlined agent connection**: Agents & API now presents a one-line installer, a clearly explained token-free project connection file, one-time Agent Setup Keys, reusable Developer API Keys, and a collapsed manual/no-CLI fallback. Generated first-time instructions use `railspress-agent connect` to compose trust approval, bootstrap exchange, secure storage, and `/prime` verification.
- **Shareable post previews**: Hosts can opt into expiring, purpose-scoped preview links for draft and scheduled posts with `config.enable_post_previews`. RailsPress generates links under the configured `blog_path`, while the host blog controller explicitly resolves signed tokens and keeps ordinary requests published-only.
- **Initializer validation**: Doctor now checks for a missing initializer and invalid Ruby syntax before application boot, reports settings that raise while the initializer is evaluated, and continues to surface RailsPress validation errors and deprecated settings after boot.
- **Installation diagnostics**: Added `bin/rails railspress:doctor`, a read-only report for resolved authentication, mounts, API encryption, deprecated initializer settings, and RailsPress migration state. Definite failures return a nonzero status while unverifiable host auth and route constraints remain warnings.
- **Upgrade workflow**: Added `bin/rails railspress:upgrade` to run configuration preflight, copy RailsPress migrations, apply all pending host migrations, and verify the result. `DRY_RUN=1` previews the work without writes, and production environments retain their normal committed-migration deployment flow.
- **Format-aware post writes**: Post create/update accepts HTML, Markdown, plain text, or automatic detection through `post[content_format]` or `X-Railspress-Content-Format`. Read responses remain canonical Action Text HTML.
- **Inline post assets**: Added `POST /api/v1/post_assets`, which accepts an image upload or signed Active Storage blob and returns canonical Action Text attachment markup.
- **Post galleries**: Added nested list/create/delete endpoints for gallery images when post images are enabled.

### Changed

- **Generated initializer defaults**: New installations receive a documented initializer covering every supported setting, with post images, post focal points, and CMS blocks enabled. Authors, inline editing, entities, and Agents & API remain opt-in; existing initializers are never overwritten.
- **Upgrade guidance**: Moved browser-admin authentication settings out of the initializer's API-only section and made doctor/upgrade the canonical local workflow, including troubleshooting for constrained mounts that return either routing 404s or successful HTML login pages to API clients.
- **Doctor output and exits**: Colorized interactive PASS/WARN/FAIL output, added explicit suggestions and conclusions, and replaced exception-style failure findings with a clean nonzero exit. Unexpected doctor exceptions are logged and rendered once as `[ERROR] railspress:doctor threw ErrorType - message`, with terminal backtraces available through `--trace`.
- **Lexxy upgrade diagnostics**: Doctor now warns importmap hosts about redundant host-owned Lexxy pins/imports, names the affected files, and recommends manual cleanup while preserving intentional host overrides.
- **Migration completeness**: Clarified in doctor output that every migration shipped by the installed RailsPress version must be copied and applied even when its optional feature is disabled.
- **Post serialization**: Post responses now include `content_format`, `gallery_images`, and signed blob metadata needed by API clients. Prime advertises content formats, inline assets, galleries, and taxonomy capabilities.
- **Plain-text imports**: `.txt` post imports now escape HTML and preserve literal paragraphs and line breaks instead of interpreting Markdown syntax.

### Fixed

- **Public rich-text code blocks**: Added engine baseline styles and documented host-app CSS that contain long preformatted lines with internal horizontal scrolling across mobile and desktop layouts, with wrapping restored for print.
- **Admin JavaScript under a nonce-based CSP**: The admin layout renders `import "railspress"` with `javascript_import_module_tag`, so the script carries the request's Content Security Policy nonce. Hosts whose `script-src` uses nonces without `'unsafe-inline'` no longer block the script that loads Lexxy and the RailsPress Stimulus controllers in the admin. Without a nonce, the rendered tag is unchanged.

### Upgrade Notes (target: Unreleased)

- These changes require no new RailsPress migrations. Existing initializers keep their current behavior; the new recommended feature defaults apply only when the install generator creates an initializer.
- Post previews remain disabled until the host blog controller implements the documented `railspress_preview` token branch and the initializer calls `config.enable_post_previews`.
- API consumers should tolerate the additive post and Prime response fields. Post content reads are HTML even when writes supplied Markdown or plain text.
- Post-image gallery capabilities remain gated by `config.enable_post_images`; inline Action Text asset uploads do not use that toggle.
- Post import jobs are not idempotent. Inspect a partially processed import before retrying it.

## [1.4.5] - 2026-08-21

### Fixed

- **Agents & API encryption setup**: Validate all three host-managed Active Record Encryption values at boot when `config.enable_api` is enabled, and raise a RailsPress-specific error with the exact `bin/rails db:encryption:init` setup command when configuration is incomplete.
- **Installer and upgrade guidance**: Detect existing Active Record Encryption configuration without writing secrets, confirm configured hosts, and print setup guidance only when values are missing.
- **Admin/API authentication boundary**: RailsPress browser controllers now inherit the host `ApplicationController` and optionally invoke `config.admin_authentication_method`, while API controllers remain isolated on `ActionController::API` with bearer-token authentication. This allows a normal unconstrained engine mount without exposing the admin UI.
- **Current administrator integration**: Added `config.current_admin_method` and `config.current_admin_proc` to resolve the host administrator recorded on API key lifecycle actions.
- **Site-scoped agent tokens**: Admin-generated API and bootstrap instructions now store exchanged tokens under a URL-derived path in `$HOME/.railspress/tokens`, keeping credentials separate across hostnames, local ports, and configured base paths.
- **Local browser assets**: Added `stimulus-rails >= 1.2.2` as an engine dependency, pin its packaged Stimulus 3.2.2 asset locally, and removed the Google Fonts import. RailsPress admin pages no longer require JSPM or Google font requests at runtime, eliminating offline/browser-test timeouts. An intentional host Stimulus pin remains authoritative.
- **Packaged documentation**: Include `docs/` and `CHANGELOG.md` in the gem so README documentation links work after installation.

### Deprecated

- **API actor names**: `current_api_actor_method`, `current_api_actor_proc`, and the `current_api_actor` controller helper remain compatibility aliases but now warn in favor of `current_admin_method`, `current_admin_proc`, and `current_railspress_admin`. They will be removed in RailsPress 2.0.

### Upgrade Notes (target: 1.4.5)

- API-enabled hosts must provide `primary_key`, `deterministic_key`, and `key_derivation_salt` through Rails credentials or `config.active_record.encryption` in every environment.
- If values are missing, run `bin/rails db:encryption:init` and store its output in the host's credentials or deployment secret-management system. RailsPress never writes these values.
- Do not replace existing production encryption credentials during a routine upgrade.
- Mount the engine normally. Protect RailsPress browser routes with `config.admin_authentication_method` (unless an inherited callback already does so) and identify the administrator with `config.current_admin_method`.
- Rename the deprecated `current_api_actor_*` settings before RailsPress 2.0.
- Hosts pinned below `stimulus-rails 1.2.2` must upgrade. No host importmap change is required unless removing an obsolete external Stimulus CDN pin.

## [1.4.4] - 2026-08-18

### Added

- **SSRF-safe remote images**: Added `ssrf_filter` as an engine dependency for remote post header-image imports.

### Security

- **Import upload containment**: Store admin uploads under server-generated names and canonicalize cleanup targets before removing files.
- **ZIP image containment**: Reject absolute, traversal, and symlinked image references that resolve outside the extraction directory.
- **Remote image destination validation**: Reject loopback, private, link-local, reserved, and other unsafe IPv4 and IPv6 destinations. Remote image redirects are rejected.
- **Dependency maintenance**: Updated the development lockfile to patched `rails-html-sanitizer 1.7.1` and `json 2.21.2` releases.

### Upgrade Notes (target: 1.4.4)

- Run `bundle update railspress-engine`.
- Remote post images must resolve directly to a public HTTP or HTTPS destination. Redirecting image URLs are no longer accepted.
- No migrations, initializer changes, or host application code changes are required.

## [1.4.3] - 2026-08-18

### Added

- **Namespaced engine query APIs**: Added `rp_search`, `rp_page`, and `rp_per_page_count` as stable, dependency-free RailsPress defaults for engine-owned search and pagination.

### Deprecated

- **Generic query method compatibility**: `search`, `page`, and `per_page_count` remain conditional compatibility methods when a host has not defined them. They now warn in favor of the corresponding `rp_*` APIs and will be removed in RailsPress 2.0.

### Fixed

- **Database-agnostic post search**: Replaced the PostgreSQL-only title-search predicate with adapter-aware Arel so admin post search works with SQLite, MySQL, and PostgreSQL.
- **Host query method collisions**: RailsPress admin and API code now use only namespaced query methods, leaving host applications free to use their own search and pagination stacks without require-order workarounds.

### Upgrade Notes (target: 1.4.3)

- Run `bundle update railspress-engine`.
- Migrate direct uses of RailsPress's `search`, `page`, and `per_page_count` defaults to `rp_search`, `rp_page`, and `rp_per_page_count`; existing compatibility calls continue to work with warnings through RailsPress 1.x.
- No migrations, initializer changes, or immediate host application code changes are required.

## [1.4.2] - 2026-08-17

### Changed

- **Lexxy dependency**: Raised the engine-managed Lexxy floor to `0.9.29`. Host applications do not need to add or import Lexxy themselves.
- **Development dependencies**: Updated Brakeman to `8.0.6`, SQLite to `2.9.6`, and the dummy app's Vips stack to current secure versions.

### Security

- **Active Storage variant processing**: Raised the Rails floor to `8.1.3.1`, which contains the fix for CVE-2026-66066, and added `image_processing >= 2.0.3, < 3` as an engine runtime dependency. Vips hosts must use ruby-vips `2.2.1+` with system libvips `8.13+` so Rails can disable unsafe operations.

### Fixed

- **CMS helper loading on newer Rails versions**: Load `Railspress::CmsHelper` as explicit gem code instead of using the deprecated `require_dependency` API. This preserves the Rails 8.1 helper load-order fix, eliminates the Rails 8.2 deprecation warning, and avoids the API removal planned for Rails 9.

### Upgrade Notes (target: 1.4.2)

- Run `bundle update railspress-engine`. If Rails is directly pinned, run `bundle update rails railspress-engine`.
- Vips hosts must verify that libvips `8.13+` is installed in every deployed environment.
- No migrations, initializer changes, or host application code changes are required.

## [1.4.1] - 2026-07-15

### Changed

- **Installer configuration guidance**: The generated RailsPress initializer now surfaces `author_scope` and the opt-in post-image and focal-point settings.
- **Active Storage variant setup documentation**: Installation, configuration, and troubleshooting guides now explain the required `image_processing` gem, processor gem, native dependency, and optional processor selection for resized or converted images.
- **CI action maintenance**: Updated GitHub Actions checkout and cache actions to their current major versions.

## [1.4.0] - 2026-07-15

### Changed

- **Lexxy stable release support**: Updated the bundled dependency set for Lexxy `0.9.24` and removed the obsolete beta-version constraint. RailsPress continues to manage Lexxy through its engine importmap and JavaScript entrypoint.
- **Dependency refresh**: Updated direct and transitive dependencies, including rubyzip, RuboCop, and Rails ecosystem packages.

### Fixed

- **Header image API fixture isolation**: Explicitly load post categories in header-image request specs so they no longer depend on randomized suite order.

### Upgrade Notes (target: 1.4.0)

- Run `bundle update railspress-engine lexxy`.
- Keep `import "railspress"` in your host JavaScript entrypoint for inline editing and other host-page RailsPress features.
- No migrations or host importmap changes are required.

## [1.3.3] - 2026-06-23

### Fixed

- **CMS helper load order**: Fixed a Rails 8.1 boot-order issue where host apps could raise `NameError: uninitialized constant Railspress::CmsHelper` while Action View loaded before the engine helper constant was available.

### Changed

- **CMS API boundaries**: Moved the non-view `Railspress::CMS` query/cache API into `lib/railspress/cms.rb` while keeping Action View rendering helpers in `app/helpers/railspress/cms_helper.rb`.

## [1.3.2] - 2026-04-15

### Changed

- **Host route-constraint guidance**: Updated configuration, API authentication, and troubleshooting docs to cover apps that mount RailsPress behind admin route constraints and must allow `/railspress/api/*` through for bearer-token auth.
- **API onboarding troubleshooting**: Added explicit diagnostics and a concrete `AdminConstraint` example so teams can resolve `404` API responses caused by host-level constraints before RailsPress auth runs.

## [1.3.1] - 2026-04-15

### Added

- **Host auth concern hook**: Added `config.admin_auth_concern` so host apps can register a concern (for example `RailspressAdminAuth`) that RailsPress includes into `Railspress::Admin::BaseController` in a reload-safe `to_prepare` hook.
- **Admin auth concern resolution**: Added `Railspress.resolved_admin_auth_concern` to resolve concern configuration from Module/String/Symbol (including snake_case symbols).
- **Request coverage for API actor auth wiring**: Added request specs for method-based API actor lookup via configured admin concern and request-scoped proc strategies.

### Changed

- **Auth documentation and installer template**: Updated docs and generated initializer comments to recommend the cleaner host concern pattern for `current_user` availability in RailsPress admin, with proc hooks documented as fallback.

## [1.3.0] - 2026-04-15

### Added

- **Versioned JSON API (`v1`)**: Added authenticated CRUD endpoints for posts, categories, and tags under `/railspress/api/v1`.
- **Post media API surface**: Added nested post resources for header image management, focal point updates, and per-context image overrides.
- **Agent/bootstrap auth flow**: Added one-time bootstrap keys (`rpb_*`) with exchange endpoint (`POST /api/v1/agent_keys/exchange`) that mints API keys (`rp_*`).
- **Prime endpoint**: Added `GET /railspress/api/v1/prime` for agent/integration capability handshake and key metadata.
- **Markdown import API**: Added `POST /railspress/api/v1/posts/imports` and status polling for markdown/text/zip imports.
- **Admin key management UI**: Added **Agents & API** admin section with create/reveal/rotate/revoke flows, copy-ready quick starts, and one-time token reveal UX.
- **Active Record Encryption-backed key storage**: Added new key models and migrations for encrypted API key and bootstrap key secret material.
- **API docs set**: Added end-user API docs for authentication, prime, posts, imports, categories, tags, and error behavior in `docs/api/*`.

### Changed

- **Instruction URL resolution**: Admin-generated API/agent instructions now resolve host in this order:
  1) `config.public_base_url`, 2) `Rails.application.routes.default_url_options`, 3) request base URL.
- **Sidebar IA**: Consolidated API setup and key management under a dedicated **Agents & API** section in admin navigation.
- **Post API behavior**: Documented and enforced draft-by-default creation with explicit publish behavior.

### Fixed

- **Dummy app API readiness**: Updated dummy app setup/initializers so API features can be exercised end-to-end in development and specs.
- **Admin author rendering robustness**: Hardened author display behavior used by admin post forms/listing serialization paths.

## [1.2.1] - 2026-04-14

### Added

- **Admin sidebar resources**: Added bottom-pinned sidebar links for Guide, Docs, and GitHub, plus visible version display and project credits linking to `avi.nyc`.

### Fixed

- **CI foreign key fixture failures**: Model specs that loaded post fixtures now also load category fixtures, preventing SQLite foreign key violations (`railspress_posts.category_id`) in clean CI databases.

## [1.2.0] - 2026-04-14

### Changed

- **Lexxy dependency policy**: RailsPress now requires `lexxy >= 0.9.0.beta` (no upper pin). Host apps can get newer Lexxy releases via normal Bundler updates (`bundle update lexxy` or `bundle update --all`), while still allowing explicit host-level pinning when needed.
- **Lexxy auto-wiring**: Lexxy is now consistently wired through RailsPress internals (engine importmap + RailsPress JavaScript entrypoint). Host apps no longer need to manually pin `lexxy` in `config/importmap.rb`.
- **Install generator behavior**: `bin/rails generate railspress:install` no longer appends a host-level `lexxy` pin to importmap; the engine handles this.
- **Admin editor UX**: Lexxy toolbar is now sticky in the admin editor for long-form editing workflows.

### Fixed

- **Inline editor stacking context bug**: Inline CMS editor menu/backdrop now avoid ancestor opacity/transform stacking context issues by being created at `document.body`, fixing invisible/dimmed editor panel behavior on styled pages.
- **Tag slug collision on post edit**: Admin post updates now correctly resolve slug-like tag input (for example `small-business`) to existing tags by slug, instead of failing with `422 Unprocessable Entity` when a name/slug collision occurs.
- **Focal point nil override safety**: `FocalPoint#override_for` now safely handles `NULL` overrides without raising errors.
- **Rubyzip 3 compatibility**: ZIP import/export internals and tests now use rubyzip 3-compatible APIs, fixing failed ZIP processing and `Zip::File::CREATE` exceptions.

### Upgrade Notes (target: 1.2.0)

- Run `bundle update railspress-engine lexxy` to adopt both RailsPress and the latest compatible Lexxy.
- Keep `import "railspress"` in host `app/javascript/application.js` for host-page features (for example inline CMS editing on public pages).
- If your app manually pins `lexxy` in host `config/importmap.rb`, remove that pin unless you intentionally need a fixed Lexxy version.
- If your app overrides the RailsPress admin layout, ensure it includes `<script type="module">import "railspress"</script>`.

## [1.0.0] - 2026-02-27

### Added

- **Blocks (Content Element CMS)**: Structured content management with groups and elements. Text and image content types with a chainable Ruby API (`Railspress::CMS.find("Group").load("Element").value`) and view helpers (`cms_value`, `cms_element`).
- **Inline CMS Editing**: Right-click any `cms_element` in the frontend to edit in place. Lazy-loads form via Turbo Frame, saves with dual Turbo Streams. Configure with `Railspress.configure { |c| c.inline_editing_check = ->(ctx) { ... } }`.
- **Image Content Elements**: Content elements can be text or image type. Image elements support upload via dropzone, `image_hint` field for admin guidance on recommended dimensions, and focal point cropping.
- **Required Content Elements**: Boolean `required` flag on content elements prevents accidental deletion of elements your application code depends on.
- **Auto-Versioning**: Content element edits automatically create `ContentElementVersion` records storing the previous value, providing a full audit trail.
- **CMS Content Export/Import**: Export content groups and elements (including images) as ZIP files. Import on another environment to sync CMS content across staging/production.
- **Content Element Thumbnails**: Image content elements show a thumbnail preview in the admin index and content group show pages.
- **Soft Deletion**: Content groups use `SoftDeletable` concern for non-destructive deletion.

## [0.1.2] - 2026-02-11

### Added

- **Focal Point System**: Set focal points on header images to control how they crop across different aspect ratios. Includes per-context overrides for hero banners, cards, and thumbnails.
- **Markdown Mode**: Toggle between rich text and markdown editing in the post form. Bidirectional conversion between HTML and markdown.
- **Custom Index Columns**: Configure which columns appear in entity index tables using `RAILSPRESS_INDEX_COLUMNS` constant or `railspress_index_columns` method.
- **Polymorphic Tagging**: New `Railspress::Taggable` concern allows any entity to have tags. Shared tag pool across all taggable models.
- **Collapsible Sidebar**: Admin sidebar can be collapsed/expanded. State persists via localStorage.
- **`blog_path` Configuration**: Configure the public blog URL path for "View" button links in admin.
- **Dropzone Uploads**: Drag-and-drop file uploads with progress indicators for imports and images.
- **Reading Time**: Auto-calculated reading time on posts based on configurable words-per-minute.
- **Entity System**: Manage any ActiveRecord model through the admin interface with the `Railspress::Entity` concern.
- **Import/Export**: Bulk import and export posts with markdown and YAML frontmatter.

### Changed

- **Polymorphic Tagging**: Tags now use a polymorphic `railspress_taggings` table instead of the previous `railspress_post_tags` join table. This enables tagging on any model, not just posts.
- **CSS Architecture**: Refactored admin CSS into component files (`buttons.css`, `cards.css`, `tables.css`, etc.) for better maintainability.
- **License**: Updated to O'Saasy License.

### Fixed

- Prevent crash when header image validation fails during post creation.
- Fix import type hidden field nesting under import params.

### Migration Notes

If upgrading from a version that used `railspress_post_tags`:

1. Run `bin/rails railspress:install:migrations` to get the new taggings migration
2. Run `bin/rails db:migrate` to create the new polymorphic table
3. Existing post-tag relationships will need to be migrated (see UPGRADING.md)
