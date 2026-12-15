# Contributing

Thanks for helping! Bug reports, test results from different Windows setups, and improvements are all welcome.

## Reporting a problem
Open an issue using the bug report template. Include your Windows version, whether drives are internal, USB or network, and the relevant lines from the file in `logs\` (remove any personal paths first).

## Making a change
1. Fork the repo and create a branch.
2. Keep Windows line endings (CRLF) in `.bat` and `.ps1` files; `.gitattributes` handles this.
3. Run `tests\run-tests.ps1` in PowerShell. It uses temporary folders and never touches your real library.
4. Add a line to `CHANGELOG.md` and open a pull request.

## Ground rules
- Safe defaults: nothing deletes user data unless the user switched it on.
- Never commit real paths, passwords, network addresses or logs.
- Keep it usable by non-technical people: plain-language messages, minimal setup.
