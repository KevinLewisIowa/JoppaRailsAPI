# Claude Code Instructions

- This is the canonical Rails API checkout. Use `/home/wilso/JoppaRailsAPI` in WSL Ubuntu 22.04 for backend edits and commands.
- Do not edit the duplicate Windows checkout at `/mnt/c/Users/wilso/source/repos/Joppa/JoppaRailsAPI`; that causes changes to diverge from this Heroku-connected checkout.
- The Angular frontend is `/mnt/c/Users/wilso/source/repos/Joppa/JoppaTest`. Windows-installed Node, npm, and `node_modules` are not reliably compatible with Linux. Do not run WSL `npm install` in that shared checkout.
- Before writing test data, inspect the existing setup and verify the target is the `joppa-api-test` Heroku app. Never target production, expose credentials, or perform destructive/irreversible data changes without explicit approval.
- Do not push or deploy changes unless explicitly asked. Preserve existing uncommitted changes.
