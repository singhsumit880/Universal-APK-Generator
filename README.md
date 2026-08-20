# AAB to Universal APK

Free GitHub-only converter for generating a universal APK from an Android App Bundle.

This project uses only GitHub services:

- GitHub Actions for conversion
- GitHub Releases for input and output files
- GitHub Secrets for optional production signing credentials
- GitHub Pages for simple instructions

## Recommended Flow

1. Create a private GitHub repository from this project.
2. Create a draft or private GitHub Release, for example `job-001`.
3. Upload your `.aab` file as a release asset.
4. Run the `Build Universal APK` workflow manually.
5. Enter the release tag and AAB asset name.
6. Download the generated `universal.apk` from the workflow artifact or release asset.

## Signing Modes

### Debug signing

Use this for internal testing only.

If no production signing secrets are configured, the workflow creates a temporary debug keystore on the GitHub runner and signs the universal APK with it.

### Release signing

Use this when the output APK must be production-signed.

Add these repository secrets:

| Secret | Description |
| --- | --- |
| `APK_KEYSTORE_BASE64` | Base64-encoded `.jks` or `.keystore` file |
| `APK_KEY_ALIAS` | Key alias |
| `APK_KEYSTORE_PASSWORD` | Keystore password |
| `APK_KEY_PASSWORD` | Key password |

Then run the workflow with `signing_mode` set to `release`.

> A signed AAB alone is not enough to produce a production-signed universal APK. Bundletool needs the APK signing key unless debug signing is acceptable.

## Workflow Inputs

| Input | Example | Notes |
| --- | --- | --- |
| `release_tag` | `job-001` | GitHub Release tag containing the AAB |
| `aab_asset_name` | `app-release.aab` | Exact release asset filename |
| `signing_mode` | `debug` or `release` | Release mode requires secrets |
| `publish_to_release` | `true` | Upload APK back to the same release |

## Local Script Layout

```text
.github/workflows/build-universal-apk.yml
scripts/
  fetch-bundletool.sh
  validate-aab.sh
  generate-universal-apk.sh
  verify-universal-apk.sh
docs/
  index.html
```

## Cost

This is designed to run with no extra paid services. It uses GitHub-hosted runners and GitHub storage. Be aware of GitHub plan limits for Actions minutes, artifact retention, release asset size, and repository storage.
