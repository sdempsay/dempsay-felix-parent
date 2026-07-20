# Dempsay felix parent
The goal of this project is to create the neccesary plumbing to create a new parent pom (org.dempsay.maven:dempsay-felix-parent) 
in this directory (parented from the org.dempsay.maven:dempsay-parent:1.0.4) that includes:
- Automatic dependencies for base osgi-services like
  - org.osgi:osgi.core, osgi-cmpn
  - org.osgi:org.osgi.service.component.annotations, org.osgi.service.metatype.annotations

- Has a configuration for the biz.aQute.bnd:bnd-maven-plugin that will -exportcontents on a property (defaulted to none), that will also import all the needed packages

This pom, combined with usaage of the org.dempsay.maven.plugin.felix:builder-maven-plugin in a target project will allow a user to build out new bundles that can be executed inside a generated,
local felix runtime.

The over all goal is a parent pom.

