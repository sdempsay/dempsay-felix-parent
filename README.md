# Dempsay felix parent

Maven parent POM for **OSGi bundle** projects that target a local Apache Felix runtime (assembled separately with [`builder-maven-plugin`](../maven-felix-builder)).

| | |
|---|---|
| **Coordinates** | `org.dempsay.maven:dempsay-felix-parent:1.1.0-SNAPSHOT` |
| **Parent** | `org.dempsay.maven:dempsay-parent:1.0.4` |
| **Packaging** | `pom` |

## What you get

### Automatic provided dependencies

Children inherit (scope `provided`):

- `org.osgi:osgi.core` **8.0.0**
- `org.osgi:org.osgi.service.component.annotations` **1.5.1**
- `org.osgi:org.osgi.service.metatype.annotations` **1.4.1**

### Lifecycle-bound bnd

`biz.aQute.bnd:bnd-maven-plugin` **7.3.0** runs `bnd-process`; the jar plugin uses the generated `META-INF/MANIFEST.MF`.

Default instructions:

| Instruction | Value |
|-------------|--------|
| `Bundle-SymbolicName` | `${project.groupId}.${project.artifactId}` |
| `-exportcontents` | `${felix.bundle.exportcontents}` (**empty by default** → no exports) |
| `-noimportjava` | `true` |
| Import-Package | bnd defaults (classpath analysis) |

Optional project-level **`bnd.bnd`**: if present, it **replaces** the inline parent `bnd` configuration (bnd-maven-plugin rule). Re-state any needed instructions in that file.

### builder-maven-plugin (opt-in)

`pluginManagement` pins:

```xml
org.dempsay.maven.plugin.felix:builder-maven-plugin:${builder-maven-plugin.version}
```

Default `${builder-maven-plugin.version}` = `1.1.0-SNAPSHOT`. No executions are bound; runtime modules declare the plugin themselves.

## Consumer recipe

```xml
<parent>
  <groupId>org.dempsay.maven</groupId>
  <artifactId>dempsay-felix-parent</artifactId>
  <version>1.1.0-SNAPSHOT</version>
</parent>

<artifactId>my-bundle</artifactId>
<packaging>jar</packaging>

<properties>
  <!-- Optional: export public API packages (default is none) -->
  <felix.bundle.exportcontents>org.example.api.*</felix.bundle.exportcontents>
</properties>
```

Then write DS components as usual (`@Component`, etc.). Pair with a separate module/project that uses `builder-maven-plugin` to materialize `target/felix-runtime` and drop your bundle jars.

## Verify this parent

```bash
mvn -DskipDocker install
# invoker IT: src/it/simple-bundle (DS component, no Export-Package by default)
```

## Non-goals (v1)

- Assembling Felix inside this parent (use builder-plugin)
- Monolithic `osgi.cmpn`
- CI pipeline

**For AI / agents using this parent:** see [AGENT-USAGE.md](AGENT-USAGE.md).

See `PRD.md` / `TODO.md` for full requirements and task status.
