# TODO

| ID | Task | Status |
|----|------|--------|
| T0 | Architecture interview with Principal Architect | complete |
| T1 | Write PRD.md, PRD-updated.md, TODO.md, ACTIONS.md, expand README | complete |
| T2 | Principal Architect reviews plan / version pins; approve implementation | complete |
| T3 | Create root `pom.xml` (parent dempsay-parent:1.0.4, packaging pom, identity 1.1.0-SNAPSHOT) | complete |
| T4 | Add property-pinned provided deps: osgi.core, component.annotations, metatype.annotations | complete |
| T5 | Configure and bind bnd-maven-plugin (baseline + export property + bnd.bnd support) | complete |
| T6 | Add builder-maven-plugin to pluginManagement with overridable version property | complete |
| T7 | Add invoker IT `src/it/simple-bundle` (DS component, manifest assertions) | complete |
| T8 | Run `mvn tidy:pom`; ensure POM formatting (2-space) | complete |
| T9 | Verify: `mvn install`, site/stage as required; fix checkstyle if any Java sources | complete |
| T10 | Finalize README consumer recipe from working POM/IT | complete |
| T11 | Update ACTIONS.md; commit with useful messages | complete |
| T12 | (Future) CI via buildscripts/java-maven java21.yaml | deferred |
| T13 | (Future) Optional invoker IT for Felix runtime + builder-plugin | deferred |
| T14 | (Future) Expanded OSGi API dependency set if consumers need it | deferred |
| T15 | (Upstream) Fix dempsay-parent versions-maven-plugin site reports (`getOutputPath`) | deferred |
