# Dempsay felix parent

Maven parent POM that supplies **bundle-side plumbing** for OSGi projects intended to run in a local Apache Felix runtime (assembled separately with [`builder-maven-plugin`](https://gitlab.com/ — sibling `maven-felix-builder`)).

**Coordinates (planned):** `org.dempsay.maven:dempsay-felix-parent:1.1.0-SNAPSHOT`  
**Parent:** `org.dempsay.maven:dempsay-parent:1.0.4`

## Goals

- Automatic **provided** dependencies for a modern minimal OSGi compile surface:
  - `org.osgi:osgi.core`
  - `org.osgi:org.osgi.service.component.annotations`
  - `org.osgi:org.osgi.service.metatype.annotations`
- Lifecycle-bound `biz.aQute.bnd:bnd-maven-plugin` for `jar` packaging:
  - `-exportcontents` from property `felix.bundle.exportcontents` (**default: none**)
  - Import-Package via **bnd defaults** (analyze what the code needs)
  - Baseline Bundle-SymbolicName / Bundle-Version / `-noimportjava`
  - Optional project-level `bnd.bnd` for overrides
- `pluginManagement` for `org.dempsay.maven.plugin.felix:builder-maven-plugin` (version property, default `1.1.0-SNAPSHOT`) so runtime projects can opt in cleanly
- Together with the builder plugin: build bundles and execute them inside a generated local Felix runtime

## Non-goals (v1)

- Assembling the Felix runtime inside this parent (use builder-plugin)
- Monolithic `osgi.cmpn` (modern minimal surface only)
- CI pipeline (deferred)

## Consumer sketch (after implementation)

```xml
<parent>
  <groupId>org.dempsay.maven</groupId>
  <artifactId>dempsay-felix-parent</artifactId>
  <version>1.1.0-SNAPSHOT</version>
</parent>

<artifactId>my-bundle</artifactId>
<packaging>jar</packaging>

<properties>
  <!-- Optional: export public API packages; default is none -->
  <felix.bundle.exportcontents>org.example.api.*</felix.bundle.exportcontents>
</properties>
```

Optional `bnd.bnd` in the project root for extra instructions. Runtime assembly remains a separate module/project using `builder-maven-plugin`.

## Status

Planning complete (see `PRD.md`, `TODO.md`). Implementation pending Principal Architect approval of the plan and version pins.
