const { withNativeFederation } = require('@angular-architects/native-federation/config');

module.exports = withNativeFederation({
  name: 'sample',
  exposes: {
    './routes': './src/routes.ts',
    './widgets': './src/widgets.ts',
  },
  shared: {
    '@angular/core': { singleton: true, strictVersion: true, requiredVersion: 'auto' },
  },
});
