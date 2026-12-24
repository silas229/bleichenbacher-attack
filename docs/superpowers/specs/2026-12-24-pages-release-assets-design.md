# Pages and release assets

## Goal

Publish the presentation on GitHub Pages as before, and provide the generated
HTML and both PDFs as GitHub Release assets.

## Behavior

- Build `animo.html`, `animo-handout.pdf`, and `touying.pdf` from the Typst
  sources using the existing Typst version and font setup.
- Keep publishing the Animo HTML as `_site/index.html` to GitHub Pages.
- On pushes to `main`, update a rolling prerelease at the `main-latest` tag
  with the three generated files.
- On pushes of `v*` tags, create a versioned release with the same files.
- Pages deployment remains limited to pushes on `main` and manual runs.
- Release publication is limited to `main` and `v*` push events.

## Implementation boundaries

Use the existing workflow and build job so both Pages and Releases consume the
same build output. Grant the workflow `contents: write` for release creation
and asset updates. A build failure must prevent both Pages deployment and
release publication.

## Validation

Check the workflow YAML and confirm that the three expected files are built
and included in the release artifact, while Pages still receives
`_site/index.html`.
