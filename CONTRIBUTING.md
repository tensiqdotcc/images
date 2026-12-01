# Contributing

Thanks for helping. Small, focused pull requests are the easiest to review.

## Before you open a pull request

1. Build what you changed (see the README's **Build**) and run `bash test/smoke.sh`.
2. Run `shellcheck -S warning` on shell scripts you touched.
3. Pin every version you add: packages by version, apps by release or commit.
4. Keep comments short and about why, not what.

A new app is a folder with a `Dockerfile` and `app/` (`app.json` and executables in
`app/services/`), built on `core` or `torch`. Its services listen on `127.0.0.1` only.

## Issues

Use the bug report form and include `tensiq version`. Questions about the Tensiq service itself go
to [tensiq.cc/docs](https://tensiq.cc/docs).

## Releases

Maintainers cut releases by running the `images` workflow with the next `rN`. By contributing you
agree that your work is licensed under Apache-2.0.
