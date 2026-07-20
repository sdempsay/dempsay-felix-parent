# PRD — dempsay-felix-parent

## Purpose

Provide a thin Maven parent POM (`org.dempsay.maven:dempsay-felix-parent`) that supplies the plumbing to build OSGi bundles for a local Apache Felix runtime, in combination with `org.dempsay.maven.plugin.felix:builder-maven-plugin` (runtime assembly).

This parent is **not** a Felix runtime. It is for **bundle projects**.

## Goals (v1)

1. Parent from `org.dempsay.maven:dempsay-parent:1.0.4`.
2. Automatic **provided** dependencies for a modern minimal OSGi compile surface:
   - `org.osgi:osgi.core`
   - `org.osgi:org.osgi.service.component.annotations`
   - `org.osgi:org.osgi.service.metatype.annotations`
3. Lifecycle-bound `biz.aQute.bnd:bnd-maven-plugin` so children with `jar` packaging get OSGi manifests with zero child plugin boilerplate.
4. Property-driven `-exportcontents` (default **none** / empty).
5. Import resolution via **bnd defaults** (analyze classpath; no forced `-importpackage: *` or optional wildcards).
6. Common OSGi baseline instructions (BSN/version, `-noimportjava`) plus support for a child `bnd.bnd` file.
7. `pluginManagement` entry for `builder-maven-plugin` (version property, default `1.1.0-SNAPSHOT`) — **no** automatic builder executions.
8. Verification via Maven Invoker IT(s) under `src/it/` (not main sources): simple bundle only.
9. Process/docs: README consumer guidance, PRD, TODO, ACTIONS. **No CI in v1.**

## Non-goals (v1)

- Wiring automatic Felix runtime assembly in this parent
- Monolithic `org.osgi:osgi.cmpn` (explicitly deferred; modern split/minimal chosen)
- Extra OSGi service API jars beyond the three listed above
- Docker / image packaging
- GitLab (or other) CI pipeline
- Multi-module sample application in main sources
- Karaf features, feature.xml, or enterprise BOM of Felix impls

## Identity

| Field | Value |
|-------|--------|
| groupId | `org.dempsay.maven` |
| artifactId | `dempsay-felix-parent` |
| version (initial) | `1.1.0-SNAPSHOT` |
| packaging | `pom` |
| parent | `org.dempsay.maven:dempsay-parent:1.0.4` |
| organization | Dempsay.org |
| license | MIT (align with sibling builder plugin) |
| distribution | Inherit from dempsay-parent (GitHub Packages); do not redeclare unless required |

## Consumer model

```text
Child POM
  parent: dempsay-felix-parent
  packaging: jar
  (optional) property felix.bundle.exportcontents
  (optional) bnd.bnd in project root
  → bnd produces OSGi bundle jar

Separate runtime project (optional)
  uses builder-maven-plugin (version from this parent's pluginManagement if desired)
  assembles local Felix tree and drops bundle jars
```

## Dependency policy

- **Mechanism:** hard `<dependencies>` (inherited automatically).
- **Scope:** `provided` for all automatic OSGi deps.
- **Surface:** modern minimal (no `osgi.cmpn`).
- **Versions:** property-pinned; latest stable at implementation time after CVE check; Principal Architect approves pins.

### Proposed pins (subject to approval at implement time)

| Artifact | Proposed version | OSV (2026-07-20) |
|----------|------------------|------------------|
| `org.osgi:osgi.core` | `8.0.0` | No known vulns |
| `org.osgi:org.osgi.service.component.annotations` | `1.5.1` | No known vulns |
| `org.osgi:org.osgi.service.metatype.annotations` | `1.4.1` | No known vulns |
| `biz.aQute.bnd:bnd-maven-plugin` | `7.3.0` | No known vulns |

Properties (names illustrative; finalize in POM):

- `osgi.core.version`
- `osgi.service.component.annotations.version`
- `osgi.service.metatype.annotations.version`
- `bnd-maven-plugin.version`
- `builder-maven-plugin.version` (default `1.1.0-SNAPSHOT`)
- `felix.bundle.exportcontents` (default empty)

## Bnd configuration

### Lifecycle

- Bind bnd so children get OSGi packaging automatically for `jar` packaging.
- Prefer the modern **`jar` goal with `<extensions>true</extensions>`** (replaces matching `maven-jar-plugin` packaging) **or** `bnd-process` + default jar plugin if implementation proves simpler with dempsay-parent. Choose one approach in implementation and document it; do not mix both for the main artifact.

### Instructions (baseline)

| Instruction | Value |
|-------------|--------|
| `-exportcontents` | `${felix.bundle.exportcontents}` (default empty → no exports) |
| Bundle-SymbolicName | Derived from project GAV (e.g. `${project.groupId}.${project.artifactId}`) |
| Bundle-Version | From `${project.version}` (Maven→OSGi version mapping via bnd) |
| `-noimportjava` | `true` |
| Import-Package | **bnd defaults only** (no explicit `*` / optional wildcards) |

### Child override

- Support project-level `bnd.bnd` (bnd-maven-plugin default `bndfile`).
- Document that `bnd.bnd` / plugin `bnd` config can extend or override parent instructions per bnd precedence rules.
- Document setting `felix.bundle.exportcontents` for public API packages.

## Builder plugin

- **pluginManagement only** for `org.dempsay.maven.plugin.felix:builder-maven-plugin`.
- Version: `${builder-maven-plugin.version}` default `1.1.0-SNAPSHOT`.
- No executions bound in this parent.

## Verification

### Local / acceptance

- `mvn install` succeeds (includes invoker IT).
- `mvn checkstyle:check` if/when Java sources exist; parent-only POM still follows tidy/checkstyle project norms as applicable.
- `mvn -DskipDocker site site:stage` succeeds (Maven project acceptance).
- Parent is tidy (`mvn tidy:pom` after POM edits).

### Invoker IT (v1)

- Location: `src/it/` (not main sources).
- **simple-bundle:** child of the parent under test; trivial DS component; asserts valid OSGi manifest; exports empty unless property set (optional second IT or property variant if cheap).
- No Felix runtime IT in v1.

## Platform

- Java **21** (inherit dempsay-parent / house standard).
- Maven as required by dempsay-parent (3.6.3+); prefer documenting 3.9+ for practical Java 21 use.
- **No CI pipeline in v1.**

## Pre-approved dependencies (v1)

Only the following **new** third-party coordinates are in scope for this parent (versions as approved pins above):

- `org.osgi:osgi.core`
- `org.osgi:org.osgi.service.component.annotations`
- `org.osgi:org.osgi.service.metatype.annotations`
- `biz.aQute.bnd:bnd-maven-plugin` (plugin)
- `org.dempsay.maven.plugin.felix:builder-maven-plugin` (pluginManagement only)
- Maven Invoker plugin (if not already managed by dempsay-parent) for ITs

Any additional dependency requires Principal Architect approval and a CVE check.

## Success criteria (v1 complete)

1. Parent installs to local repo as `org.dempsay.maven:dempsay-felix-parent:1.1.0-SNAPSHOT`.
2. Invoker simple-bundle IT passes.
3. README documents consumer usage (parent GAV, export property, optional `bnd.bnd`, how builder plugin relates).
4. `ACTIONS.md` / `TODO.md` / `PRD-updated.md` maintained per house process.
5. Changes committed with useful messages.
6. Checkstyle / site / tidy acceptance per Maven house rules where applicable.

## Open items for implementation (not blocking PRD)

- Final choice: bnd `jar`+extensions vs `bnd-process` (document the winner).
- Exact BSN formula if dempsay convention differs from `${project.groupId}.${project.artifactId}`.
- Whether to also put OSGi deps in `dependencyManagement` for version reuse when children override scope (optional nicety).
