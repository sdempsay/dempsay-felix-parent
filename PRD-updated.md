# PRD-updated

Learned / decided requirements during architecture interview (2026-07-20). Not a full restatement of PRD.md.

## Decisions

| Topic | Decision |
|-------|----------|
| Auto OSGi deps mechanism | Hard inherited `<dependencies>` |
| Auto OSGi deps scope | `provided` |
| OSGi surface | Modern minimal: `osgi.core` + DS annotations + metatype annotations (no `osgi.cmpn`) |
| cmpn vs modern | Modern preferred; confirmed compatible with current Felix (compile APIs vs runtime impls) |
| bnd activation | Bound into child lifecycle (automatic) |
| Import packages | Bnd defaults only |
| Export | Property `felix.bundle.exportcontents`, default empty |
| Extra bnd | Baseline (BSN, version, `-noimportjava`) + support child `bnd.bnd` |
| builder-maven-plugin | `pluginManagement` only; version property default `1.1.0-SNAPSHOT` |
| Child packaging | `jar` (bnd produces OSGi headers) |
| Parent GAV version | `1.1.0-SNAPSHOT` (align with builder line) |
| dempsay-parent pin | `1.0.4` |
| Verification | Invoker IT under `src/it/`, simple bundle only; not main sources |
| CI | None in v1 |
| distributionManagement | Inherit dempsay-parent only |
| Dependency versions | Latest stable, property-pinned, CVE-checked; propose then lock |
| Process artifacts | Full set: PRD, PRD-updated, TODO, ACTIONS, expanded README |

## Proposed version pins (OSV empty / no known issues, 2026-07-20)

- `osgi.core` **8.0.0**
- `org.osgi.service.component.annotations` **1.5.1**
- `org.osgi.service.metatype.annotations` **1.4.1**
- `bnd-maven-plugin` **7.3.0**

## Related stack

- Sibling: `maven-felix-builder` → `org.dempsay.maven.plugin.felix:builder-maven-plugin:1.1.0-SNAPSHOT`
- Runtime assembly remains the builder plugin’s job; this parent is bundle-side plumbing only.

## Implementation notes (2026-07-20)

- Bnd approach chosen: **`bnd-process` + maven-jar-plugin `manifestFile`** (matches `exceptional`), not `jar` goal + extensions.
- Locked pins: osgi.core 8.0.0, component.annotations 1.5.1, metatype.annotations 1.4.1, bnd-maven-plugin 7.3.0.
- Site workaround: `maven-site-plugin` `generateReports=false` on this parent only (`inherited=false`) because dempsay-parent’s versions-maven-plugin reports fail with site 3.12.1. Tracked as upstream parent fix (TODO T15).
