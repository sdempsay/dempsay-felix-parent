# AGENT-USAGE: dempsay-felix-parent

How to **use** this parent POM when scaffolding or building OSGi bundle projects. For product requirements and history, see [PRD.md](PRD.md) and [README.md](README.md). For assembling a Felix runtime (not bundles), use sibling **builder-maven-plugin** — see that repo’s [AGENT-USAGE.md](../maven-felix-builder/AGENT-USAGE.md).

## What it does

This is a **Maven parent** for **bundle modules** (`packaging` `jar`). Children automatically get:

1. **Provided** OSGi compile dependencies (core + DS/metatype annotations)
2. **Lifecycle-bound bnd** (`bnd-process`) so the built jar is an OSGi bundle
3. **Default no package exports** unless the child sets a property
4. **pluginManagement** for `builder-maven-plugin` (version only; no runtime assembly)

It does **not**:

- Start Felix or create `target/felix-runtime/`
- Include `osgi.cmpn` or a large OSGi API BOM
- Run Docker / image packaging

## Coordinates

| Field | Value |
|-------|--------|
| groupId | `org.dempsay.maven` |
| artifactId | `dempsay-felix-parent` |
| version | Match installed (e.g. `1.1.0-SNAPSHOT` after `mvn install` of this repo) |
| packaging | `pom` |
| grandparent | `org.dempsay.maven:dempsay-parent:1.0.4` |

**Prerequisite:** parent is installed/available in the Maven repo the consumer uses (`mvn -DskipDocker install` from this repo if using a SNAPSHOT).

## Minimal consumer POM (bundle)

```xml
<?xml version="1.0" encoding="UTF-8"?>
<project xmlns="http://maven.apache.org/POM/4.0.0"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0 https://maven.apache.org/xsd/maven-4.0.0.xsd">
  <modelVersion>4.0.0</modelVersion>

  <parent>
    <groupId>org.dempsay.maven</groupId>
    <artifactId>dempsay-felix-parent</artifactId>
    <version>1.1.0-SNAPSHOT</version>
  </parent>

  <groupId>org.example</groupId>
  <artifactId>my-bundle</artifactId>
  <version>1.0.0-SNAPSHOT</version>
  <packaging>jar</packaging>

  <properties>
    <!-- Optional: export public packages. Default is empty = no Export-Package. -->
    <!-- <felix.bundle.exportcontents>org.example.api.*</felix.bundle.exportcontents> -->
  </properties>
</project>
```

**Do not redeclare** the OSGi annotation/core jars unless you need a different version or scope — they are already inherited as `provided`.

Build:

```bash
mvn -DskipDocker package
```

Inspect the bundle:

```bash
unzip -p target/my-bundle-*.jar META-INF/MANIFEST.MF
# Expect Bundle-SymbolicName, Bundle-Version, Bundle-ManifestVersion
# Default: no Export-Package; packages stay Private-Package
```

## Inherited OSGi dependencies

All scope **`provided`** (compile-only; not packaged into the bundle):

| Artifact | Property | Default version |
|----------|----------|-----------------|
| `org.osgi:osgi.core` | `osgi.core.version` | `8.0.0` |
| `org.osgi:org.osgi.service.component.annotations` | `osgi.service.component.annotations.version` | `1.5.1` |
| `org.osgi:org.osgi.service.metatype.annotations` | `osgi.service.metatype.annotations.version` | `1.4.1` |

Override a pin only when necessary:

```xml
<properties>
  <osgi.core.version>8.0.0</osgi.core.version>
</properties>
```

**Not included:** `org.osgi:osgi.cmpn`, Config Admin API jar, SCR implementation, Felix framework jars. Add extra **API** jars as `provided` if code needs them. **Implementations** (SCR, ConfigAdmin, etc.) belong in the **runtime** project’s `compile` dependencies for builder-plugin, not as embeddable bundle deps.

## Bnd behavior (what agents must know)

### Lifecycle

| Piece | Behavior |
|-------|----------|
| `bnd-maven-plugin` | Bound: goal `bnd-process` (writes `target/classes/META-INF/MANIFEST.MF`, OSGI-INF, …) |
| `maven-jar-plugin` | Configured to use that generated `manifestFile` |
| Child packaging | Use **`jar`** (not custom `bundle` packaging) |

### Default instructions (when no `bnd.bnd`)

| Instruction | Value |
|-------------|--------|
| `Bundle-SymbolicName` | `${project.groupId}.${project.artifactId}` |
| `-exportcontents` | `${felix.bundle.exportcontents}` (default **empty**) |
| `-noimportjava` | `true` |
| Import-Package | **bnd defaults** (analyze bytecode/classpath — do not force `*` or `resolution:=optional` unless the user asks) |

### Exporting packages

Default is **no public exports** (good for pure impl/DS bundles).

To export:

```xml
<properties>
  <felix.bundle.exportcontents>org.example.api,org.example.api.*</felix.bundle.exportcontents>
</properties>
```

### Optional `bnd.bnd`

If the project root contains **`bnd.bnd`**, bnd-maven-plugin **ignores** the parent’s inline `<bnd>` block. The file becomes the full instruction set — you **must re-state** BSN/export/noimportjava (or whatever you need) inside `bnd.bnd`.

Prefer the property for exports when possible; use `bnd.bnd` only for advanced instructions.

### Declarative Services

Use standard annotations; bnd generates `OSGI-INF` and `Service-Component`:

```java
import org.osgi.service.component.annotations.Component;

@Component(service = MyService.class)
public class MyComponent implements MyService {
  // ...
}
```

## Multi-module pattern (bundle + Felix runtime)

Recommended split:

```text
your-app/
  pom.xml                 # aggregator (optional)
  my-bundle/
    pom.xml               # parent = dempsay-felix-parent, packaging jar
    src/main/java/...
  runtime/
    pom.xml               # builder-maven-plugin; depends on my-bundle + Felix impls
    src/main/felix/
      conf/               # optional
      etc/                # optional
```

### Runtime module sketch

The parent only **manages** the builder plugin version. The runtime module still declares executions:

```xml
<project>
  <modelVersion>4.0.0</modelVersion>
  <!-- Can parent from dempsay-parent or dempsay-felix-parent; either works.
       If using dempsay-felix-parent, OSGi provided deps are inherited but usually unused here. -->

  <groupId>org.example</groupId>
  <artifactId>my-runtime</artifactId>
  <version>1.0.0-SNAPSHOT</version>
  <packaging>pom</packaging>

  <dependencies>
    <!-- Bundle to install into Felix -->
    <dependency>
      <groupId>org.example</groupId>
      <artifactId>my-bundle</artifactId>
      <version>${project.version}</version>
    </dependency>
    <!-- Framework service implementations (examples) -->
    <dependency>
      <groupId>org.apache.felix</groupId>
      <artifactId>org.apache.felix.scr</artifactId>
      <version>2.1.12</version>
    </dependency>
  </dependencies>

  <build>
    <plugins>
      <plugin>
        <groupId>org.dempsay.maven.plugin.felix</groupId>
        <artifactId>builder-maven-plugin</artifactId>
        <!-- version optional if this POM’s parent is dempsay-felix-parent -->
        <extensions>true</extensions>
        <executions>
          <execution>
            <id>layout</id>
            <goals><goal>felix-layout</goal></goals>
          </execution>
          <execution>
            <id>bundles</id>
            <goals><goal>download-bundles</goal></goals>
          </execution>
          <execution>
            <id>resources</id>
            <goals><goal>copy-resources</goal></goals>
          </execution>
        </executions>
      </plugin>
    </plugins>
  </build>
</project>
```

Details (conf vs config, direct compile deps only, etc.): **builder-maven-plugin** `AGENT-USAGE.md`.

## Properties agents may set

| Property | Default | Purpose |
|----------|---------|---------|
| `felix.bundle.exportcontents` | empty | Packages for `-exportcontents` |
| `bnd-maven-plugin.version` | `7.3.0` | Override bnd plugin version |
| `builder-maven-plugin.version` | `1.1.0-SNAPSHOT` | Override managed builder version |
| `osgi.core.version` | `8.0.0` | Override core API |
| `osgi.service.component.annotations.version` | `1.5.1` | Override DS annotations |
| `osgi.service.metatype.annotations.version` | `1.4.1` | Override metatype annotations |

## Agent checklist

1. Install this parent if needed: from this repo, `mvn -DskipDocker install`.
2. Consumer module: `<parent>` → `dempsay-felix-parent`, `<packaging>jar</packaging>`.
3. Write code with OSGi DS annotations; do not add redundant provided OSGi deps unless required.
4. Leave `felix.bundle.exportcontents` empty unless the module is a public API bundle.
5. Prefer parent bnd defaults; only add `bnd.bnd` when you need instructions beyond export/BSN.
6. `mvn -DskipDocker package` and verify `Bundle-SymbolicName` / DS metadata in the jar.
7. For a runnable Felix tree, add a **separate** module with **builder-maven-plugin** (not this parent alone).
8. Runtime: declare your bundle + SCR/etc as **direct `compile`** dependencies for `download-bundles`.

## Common mistakes

| Mistake | Fix |
|---------|-----|
| Using this parent expecting `target/felix-runtime` | Use **builder-maven-plugin** for runtime assembly |
| Setting packaging to `bundle` | Use **`jar`**; bnd produces the OSGi manifest |
| Expecting packages to export by default | Set **`felix.bundle.exportcontents`** or accept Private-Package |
| Adding `bnd.bnd` and losing BSN/export defaults | `bnd.bnd` **replaces** parent `<bnd>`; copy needed instructions into the file |
| Putting Felix SCR/impl jars as provided deps on the bundle “to compile” | Prefer APIs for compile; put **impls** on the **runtime** module for installation |
| Embedding OSGi API jars into the bundle | Keep them **provided**; they come from the framework/runtime |
| Forcing `Import-Package: *` or `resolution:=optional` | Leave bnd defaults unless the user explicitly requires otherwise |
| Redeclaring parent OSGi deps as `compile` | Keeps them provided; wrong scope can change packaging/transitivity |

## Reference IT

In this repo, **`src/it/simple-bundle`** is the canonical consumer example:

- Parents `dempsay-felix-parent`
- Trivial `@Component` service
- Asserts OSGi manifest headers, **no** `Export-Package`, and `OSGI-INF` present

Copy that shape when generating a new bundle module.

## Environment

- Stack targets **Java 21** (via dempsay-parent).
- Consumer builds: modern Maven (3.6.3+; 3.9+ recommended).
- This parent project: `mvn -DskipDocker install` runs invoker IT; checkstyle/tidy apply from dempsay-parent.
