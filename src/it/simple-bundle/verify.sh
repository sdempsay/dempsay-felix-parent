#!/bin/sh
set -e

jar=$(ls target/*.jar 2>/dev/null | grep -v sources | grep -v javadoc | head -1)
if [ -z "$jar" ]; then
  echo "No main jar under target/"
  exit 1
fi

manifest=$(mktemp)
trap 'rm -f "$manifest"' EXIT
unzip -p "$jar" META-INF/MANIFEST.MF > "$manifest"

echo "---- MANIFEST.MF from $jar ----"
cat "$manifest"
echo "--------------------------------"

grep -q 'Bundle-ManifestVersion:' "$manifest" || {
  echo "Missing Bundle-ManifestVersion"
  exit 1
}
grep -q 'Bundle-SymbolicName:' "$manifest" || {
  echo "Missing Bundle-SymbolicName"
  exit 1
}
grep -q 'Bundle-Version:' "$manifest" || {
  echo "Missing Bundle-Version"
  exit 1
}

# Default felix.bundle.exportcontents is empty → no Export-Package header expected
if grep -q 'Export-Package:' "$manifest"; then
  echo "Unexpected Export-Package (exportcontents should default to none)"
  exit 1
fi

# DS component should produce OSGI-INF metadata and a Service-Component header
if ! unzip -l "$jar" | grep -q 'OSGI-INF/'; then
  echo "Missing OSGI-INF Declarative Services metadata in jar"
  exit 1
fi

echo "simple-bundle IT OK"
