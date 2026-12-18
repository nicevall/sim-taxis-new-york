# Gitmoji del proyecto

Copia de la tabla de gitmoji de la tesis del 18 de diciembre de 2026. El hook `.githooks/commit-msg` valida cada commit contra esta tabla y contra el vocabulario de scopes de abajo.

## Tabla de emojis — elegir según el cambio principal

| Situación | Emoji | Código | Tipo | Ejemplo completo |
|-----------|-------|--------|------|-----------------|
| Introduce new features. | ✨ | `:sparkles:` | feat | `✨ feat: introduce new features.` |
| Fix a bug. | 🐛 | `:bug:` | fix | `🐛 fix: fix a bug.` |
| Improve structure / format of the code. | 🎨 | `:art:` | style | `🎨 style: improve structure / format of the code.` |
| Improve performance. | ⚡️ | `:zap:` | perf | `⚡️ perf: improve performance.` |
| Remove code or files. | 🔥 | `:fire:` | remove | `🔥 remove: remove code or files.` |
| Critical hotfix. | 🚑️ | `:ambulance:` | hotfix | `🚑️ hotfix: critical hotfix.` |
| Add or update documentation. | 📝 | `:memo:` | docs | `📝 docs: add or update documentation.` |
| Deploy stuff. | 🚀 | `:rocket:` | release | `🚀 release: deploy stuff.` |
| Add or update the UI and style files. | 💄 | `:lipstick:` | ui | `💄 ui: add or update the ui and style files.` |
| Begin a project. | 🎉 | `:tada:` | init | `🎉 init: begin a project.` |
| Add, update, or pass tests. | ✅ | `:white_check_mark:` | test | `✅ test: add, update, or pass tests.` |
| Fix security or privacy issues. | 🔒️ | `:lock:` | security | `🔒️ security: fix security or privacy issues.` |
| Add or update secrets. | 🔐 | `:closed_lock_with_key:` | secrets | `🔐 secrets: add or update secrets.` |
| Release / Version tags. | 🔖 | `:bookmark:` | release | `🔖 release: release / version tags.` |
| Fix compiler / linter warnings. | 🚨 | `:rotating_light:` | lint | `🚨 lint: fix compiler / linter warnings.` |
| Work in progress. | 🚧 | `:construction:` | wip | `🚧 wip: work in progress.` |
| Fix CI Build. | 💚 | `:green_heart:` | ci | `💚 ci: fix ci build.` |
| Downgrade dependencies. | ⬇️ | `:arrow_down:` | deps | `⬇️ deps: downgrade dependencies.` |
| Upgrade dependencies. | ⬆️ | `:arrow_up:` | deps | `⬆️ deps: upgrade dependencies.` |
| Pin dependencies to specific versions. | 📌 | `:pushpin:` | deps | `📌 deps: pin dependencies to specific versions.` |
| Add or update CI build system. | 👷 | `:construction_worker:` | ci | `👷 ci: add or update ci build system.` |
| Add or update analytics or track code. | 📈 | `:chart_with_upwards_trend:` | analytics | `📈 analytics: add or update analytics or track code.` |
| Refactor code. | ♻️ | `:recycle:` | refactor | `♻️ refactor: refactor code.` |
| Add a dependency. | ➕ | `:heavy_plus_sign:` | add-dep | `➕ add-dep: add a dependency.` |
| Remove a dependency. | ➖ | `:heavy_minus_sign:` | rm-dep | `➖ rm-dep: remove a dependency.` |
| Add or update configuration files. | 🔧 | `:wrench:` | config | `🔧 config: add or update configuration files.` |
| Add or update development scripts. | 🔨 | `:hammer:` | scripts | `🔨 scripts: add or update development scripts.` |
| Internationalization and localization. | 🌐 | `:globe_with_meridians:` | i18n | `🌐 i18n: internationalization and localization.` |
| Fix typos. | ✏️ | `:pencil2:` | fix | `✏️ fix: fix typos.` |
| Write bad code that needs to be improved. | 💩 | `:poop:` | poop | `💩 poop: write bad code that needs to be improved.` |
| Revert changes. | ⏪️ | `:rewind:` | revert | `⏪️ revert: revert changes.` |
| Merge branches. | 🔀 | `:twisted_rightwards_arrows:` | merge | `🔀 merge: merge branches.` |
| Add or update compiled files or packages. | 📦️ | `:package:` | build | `📦️ build: add or update compiled files or packages.` |
| Update code due to external API changes. | 👽️ | `:alien:` | api | `👽️ api: update code due to external api changes.` |
| Move or rename resources (e.g.: files, paths, routes). | 🚚 | `:truck:` | move | `🚚 move: move or rename resources (e.g.: files, paths, routes).` |
| Add or update license. | 📄 | `:page_facing_up:` | license | `📄 license: add or update license.` |
| Introduce breaking changes. | 💥 | `:boom:` | breaking | `💥 breaking: introduce breaking changes.` |
| Add or update assets. | 🍱 | `:bento:` | assets | `🍱 assets: add or update assets.` |
| Improve accessibility. | ♿️ | `:wheelchair:` | a11y | `♿️ a11y: improve accessibility.` |
| Add or update comments in source code. | 💡 | `:bulb:` | docs | `💡 docs: add or update comments in source code.` |
| Add or update text and literals. | 💬 | `:speech_balloon:` | text | `💬 text: add or update text and literals.` |
| Perform database related changes. | 🗃️ | `:card_file_box:` | db | `🗃️ db: perform database related changes.` |
| Add or update logs. | 🔊 | `:loud_sound:` | logs | `🔊 logs: add or update logs.` |
| Remove logs. | 🔇 | `:mute:` | logs | `🔇 logs: remove logs.` |
| Add or update contributor(s). | 👥 | `:busts_in_silhouette:` | docs | `👥 docs: add or update contributor(s).` |
| Improve user experience / usability. | 🚸 | `:children_crossing:` | ux | `🚸 ux: improve user experience / usability.` |
| Make architectural changes. | 🏗️ | `:building_construction:` | arch | `🏗️ arch: make architectural changes.` |
| Work on responsive design. | 📱 | `:iphone:` | ui | `📱 ui: work on responsive design.` |
| Mock things. | 🤡 | `:clown_face:` | mock | `🤡 mock: mock things.` |
| Add or update an easter egg. | 🥚 | `:egg:` | feat | `🥚 feat: add or update an easter egg.` |
| Add or update a .gitignore file. | 🙈 | `:see_no_evil:` | config | `🙈 config: add or update a .gitignore file.` |
| Add or update snapshots. | 📸 | `:camera_flash:` | test | `📸 test: add or update snapshots.` |
| Perform experiments. | ⚗️ | `:alembic:` | experiment | `⚗️ experiment: perform experiments.` |
| Improve SEO. | 🔍️ | `:mag:` | seo | `🔍️ seo: improve seo.` |
| Add or update types. | 🏷️ | `:label:` | types | `🏷️ types: add or update types.` |
| Add or update seed files. | 🌱 | `:seedling:` | seed | `🌱 seed: add or update seed files.` |
| Add, update, or remove feature flags. | 🚩 | `:triangular_flag_on_post:` | feat | `🚩 feat: add, update, or remove feature flags.` |
| Catch errors. | 🥅 | `:goal_net:` | fix | `🥅 fix: catch errors.` |
| Add or update animations and transitions. | 💫 | `:dizzy:` | ui | `💫 ui: add or update animations and transitions.` |
| Deprecate code that needs to be cleaned up. | 🗑️ | `:wastebasket:` | cleanup | `🗑️ cleanup: deprecate code that needs to be cleaned up.` |
| Work on code related to authorization, roles and permissions. | 🛂 | `:passport_control:` | auth | `🛂 auth: work on code related to authorization, roles and permissions.` |
| Simple fix for a non-critical issue. | 🩹 | `:adhesive_bandage:` | fix | `🩹 fix: simple fix for a non-critical issue.` |
| Data exploration/inspection. | 🧐 | `:monocle_face:` | inspect | `🧐 inspect: data exploration/inspection.` |
| Remove dead code. | ⚰️ | `:coffin:` | remove | `⚰️ remove: remove dead code.` |
| Add a failing test. | 🧪 | `:test_tube:` | test | `🧪 test: add a failing test.` |
| Add or update business logic. | 👔 | `:necktie:` | logic | `👔 logic: add or update business logic.` |
| Add or update healthcheck. | 🩺 | `:stethoscope:` | health | `🩺 health: add or update healthcheck.` |
| Infrastructure related changes. | 🧱 | `:bricks:` | infra | `🧱 infra: infrastructure related changes.` |
| Improve developer experience. | 🧑‍💻 | `:technologist:` | dx | `🧑‍💻 dx: improve developer experience.` |
| Add sponsorships or money related infrastructure. | 💸 | `:money_with_wings:` | sponsor | `💸 sponsor: add sponsorships or money related infrastructure.` |
| Add or update code related to multithreading or concurrency. | 🧵 | `:thread:` | concurrency | `🧵 concurrency: add or update code related to multithreading or concurrency.` |
| Add or update code related to validation. | 🦺 | `:safety_vest:` | validation | `🦺 validation: add or update code related to validation.` |
| Improve offline support. | ✈️ | `:airplane:` | offline | `✈️ offline: improve offline support.` |
| Code that adds backwards compatibility. | 🦖 | `:t-rex:` | legacy | `🦖 legacy: code that adds backwards compatibility.` |

---

## Formato exacto

```
<emoji> <tipo>(<scope>): <descripción en minúsculas>
```

- **scope** = el artefacto tocado. **Vocabulario cerrado, no se inventa** — ver §Nomenclatura.
- **descripción** = qué hiciste, sin punto al final, máximo 72 caracteres
- Si el cambio toca varios artefactos → el principal; si no hay uno principal → **sin scope**

---


## Nomenclatura de scopes

| Scope | Qué cubre |
|---|---|
| `escena` | escenas de `escenas/` (main, taxi, edificio) |
| `scripts` | scripts de `scripts/` |
| `web` | exportación y publicación en `docs/`, preset Web |
| `docs` | README y documentación |
| `config` | project.godot, .gitignore, hooks y herramientas |
| `deps` | modelos, texturas y otros recursos externos |
