# Module template context

TPL-001 provides a buildable sample manifest, versioned contracts, backend artifacts,
boundary tests, schema baseline, remote routes and widgets, and empty seed collections.
The backend imports the CORE-001 snapshot BOM. The remote follows the merged WEB-001
route export. The next story will automate module creation from this template.

Backend verification requires Java 25 and the snapshot BOM and shared kernel installed
from platform revision `852e6eb810851970df00be14f374dbe3753b22c3`.
From a platform checkout at that revision, run
`mvn -pl arkaa-bom,shared-kernel -am install`. Then run `mvn verify` here.
Repository verification uses a read-only `PLATFORM_READ_TOKEN` scoped to the private
platform repository to install the same snapshot.

For a standalone start, supply `SPRING_DATASOURCE_URL`, `SPRING_DATASOURCE_USERNAME`
and `SPRING_DATASOURCE_PASSWORD` for the module database, then run
`java -jar sample-boot/target/sample-boot-0.1.0-SNAPSHOT.jar`. The baseline creates
the module schema and records migration history there.

With Node.js 24, run `npm ci`, `npm run build` and `npm test` in `sample-ui`.
The shell can load `./routes` and `./widgets` through the built
`dist/sample/browser/remoteEntry.json` for entitled tenants.
