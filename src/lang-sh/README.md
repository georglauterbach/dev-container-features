
# Programming Language | Shell (lang-sh)

This Feature provides language support for Shell.

## Example Usage

```json
"features": {
    "ghcr.io/georglauterbach/dev-container-features/lang-sh:0": {}
}
```



## Customizations

### VS Code Extensions

- `mads-hartmann.bash-ide-vscode`
- `timonwong.shellcheck`

## Extended Description

### Repository Configuration

This Feature does not provide an opinionated ShellCheck configuration. Instead, it assumes you configure ShellCheck via [`.editorconfig`](https://editorconfig.org/) (preferred) or `.shellcheckrc`. An example `.editorconfig` file could look like this (taken from [github.com/georglauterbach/template](https://github.com/georglauterbach/template)):

```ini
[*]
# ... other rules

# Put the shellcheck rules into the `[*]` section
# so that rules apply to all files, even those
# fed into shellcheck via stdin (e.g., by IDEs)
shellcheck.enable=all
shellcheck.extended-analysis=true
shellcheck.external-sources=true
shellcheck.source-path=SCRIPTDIR
shellcheck.disable=SC2310,SC2312

[*.sh]
binary_next_line   = true
switch_case_indent = true
space_redirects    = false
keep_padding       = false
function_next_line = false
```


---

_Note: This file was auto-generated from the [devcontainer-feature.json](https://github.com/georglauterbach/dev-container-features/blob/main/src/lang-sh/devcontainer-feature.json).  Add additional notes to a `NOTES.md`._
