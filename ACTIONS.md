# ACTIONS

## 2026-07-20

- Read project `README.md` (parent POM goals: OSGi deps, bnd export property, pair with builder-maven-plugin).
- Reviewed sibling `maven-felix-builder` (builder-maven-plugin 1.1.0-SNAPSHOT, dempsay-parent 1.0.4, Felix runtime ITs) and local `dempsay-parent:1.0.4` POM.
- Conducted Principal Architect interview (one question at a time); locked v1 decisions into PRD / PRD-updated / TODO.
- Key decisions: hard `provided` modern-minimal OSGi deps; lifecycle-bound bnd; export via `felix.bundle.exportcontents` (default empty); import = bnd defaults; builder only in pluginManagement; invoker simple-bundle IT only; no CI v1; parent version `1.1.0-SNAPSHOT`.
- Proposed dependency pins from Maven Central + OSV query (no known vulns reported): osgi.core 8.0.0, component.annotations 1.5.1, metatype.annotations 1.4.1, bnd-maven-plugin 7.3.0.
- Expanded README with goals, non-goals, and consumer sketch (implementation not started pending plan approval).

## 2026-07-20 (implementation)

- Implemented `org.dempsay.maven:dempsay-felix-parent:1.1.0-SNAPSHOT` parent POM:
  - Provided deps: osgi.core 8.0.0, component.annotations 1.5.1, metatype.annotations 1.4.1
  - Bound `bnd-maven-plugin` 7.3.0 `bnd-process` + jar `manifestFile` (same pattern as exceptional)
  - Baseline: BSN from GAV, `-exportcontents: ${felix.bundle.exportcontents}` (default empty), `-noimportjava: true`
  - `pluginManagement` for builder-maven-plugin (`builder-maven-plugin.version` default 1.1.0-SNAPSHOT)
  - Invoker IT `src/it/simple-bundle`: DS HelloComponent, verifies Bundle-* headers, no Export-Package, OSGI-INF present
- Chose `bnd-process` (not `jar`+extensions) for dempsay-parent / exceptional compatibility
- Site: dempsay-parent versions reports break site 3.12.1 (`AbstractVersionsReport.getOutputPath`); configured `maven-site-plugin` `generateReports=false` (inherited false) so `site site:stage` succeeds; same root failure reproduces on builder/exceptional without workaround
- Verified: `mvn -DskipDocker install` SUCCESS (IT passed); `mvn -DskipDocker site site:stage` SUCCESS
- Added `AGENT-USAGE.md` — consumer-facing guide for AI/agents (coordinates, minimal POM, bnd/export rules, multi-module runtime split, checklist, common mistakes)
