/// The three separate apps built from this code.
enum Flavor {
  /// The backend on the developer's machine, through `adb reverse`.
  dev('http://localhost:8080'),

  // No domain is chosen yet, so these two cannot reach a backend. `.invalid`
  // never resolves; task B12 brings the real addresses.
  staging('https://api.staging.sangh.invalid'),
  prod('https://api.sangh.invalid');

  const Flavor(this.apiBaseUrl);

  final String apiBaseUrl;
}
