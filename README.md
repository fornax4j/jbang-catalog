# fornax4j JBang catalog

[JBang](https://www.jbang.dev) aliases for [Fornax](https://fornax4j.org): `jbang fornax@fornax4j` runs the `fornax`
command without installing it. See [Installing it](https://fornax4j.org/docs/guides/cli/#installing-it).

`jbang-catalog.json` is a copy of the one in [liberation-data/fornax](https://github.com/liberation-data/fornax/blob/main/jbang-catalog.json).
Change it there; it is copied here after each release.

`./check-drift.sh` compares it with the catalog in Fornax's latest release. GitHub runs it every day, on pull requests
and on pushes to main, and it fails if the two differ. GitHub turns the daily run off after 60 days without activity
here; enable it again from the Actions tab.
