# Arkaa module template

Use this repository as the starting point for an independently built and deployed
Arkaa module. The sample provides public contracts, a hexagonal backend, a
standalone service, a federated UI, and schema and seed starting points.

Use [the build and verification instructions](docs/context.md) and
[the module specification outline](spec/README.md).

## Generate a module

Run the generator from the directory where you want the new checkout. Use the
module code for the manifest, the display name for the UI and contracts, and
the database schema in the form `<module>service`.

```sh
/path/to/arkaa-module-template/scripts/new-module.sh --dry-run INV 'Inventory' inventoryservice
```

This creates `arkaa-module-inventory` locally from the template's current commit.
Omit `--dry-run` to create and push a private repository in Arkaa-Digital.
Publishing requires repository creation and push access. Configure the generated
repository's platform read access as described in its context before opening
its first pull request.

## Licence

Copyright Arkaa Digital. All rights reserved. See [LICENSE](LICENSE); public visibility grants no right to use this code.
