# TODO

| ID | Task | Status |
|----|------|--------|
| T0 | Architecture interview with Principal Architect | complete |
| T1 | Write PRD.md, PRD-updated.md, TODO.md, ACTIONS.md, expand README | complete |
| T2 | Principal Architect reviews plan / version pins; approve implementation | pending |
| T3 | Create root `pom.xml` (parent dempsay-parent:1.0.4, packaging pom, identity 1.1.0-SNAPSHOT) | pending |
| T4 | Add property-pinned provided deps: osgi.core, component.annotations, metatype.annotations | pending |
| T5 | Configure and bind bnd-maven-plugin (baseline + export property + bnd.bnd support) | pending |
| T6 | Add builder-maven-plugin to pluginManagement with overridable version property | pending |
| T7 | Add invoker IT `src/it/simple-bundle` (DS component, manifest assertions) | pending |
| T8 | Run `mvn tidy:pom`; ensure POM formatting (2-space) | pending |
| T9 | Verify: `mvn install`, site/stage as required; fix checkstyle if any Java sources | pending |
| T10 | Finalize README consumer recipe from working POM/IT | pending |
| T11 | Update ACTIONS.md; commit with useful messages | pending |
| T12 | (Future) CI via buildscripts/java-maven java21.yaml | deferred |
| T13 | (Future) Optional invoker IT for Felix runtime + builder-plugin | deferred |
| T14 | (Future) Expanded OSGi API dependency set if consumers need it | deferred |
