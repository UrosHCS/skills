# skills

The idea is to maintain skills in this repo an then sync them to `~/.agents/skills/`.

Skills are grouped into folders under `skills/`:

- `personal`: skills written by Uros
- `matt-like`: skills that came from Matt Pocock

To install them, pass a comma-separated list of folders:

```bash
./setup.sh personal,matt-like
./setup.sh personal,matt-like --skip=review-unstaged-changes,jira-gitlab
```

This **deletes every skill in `~/.agents/skills/`**, including ones that didn't come from this repo, then copies the selected ones there and points `~/.claude/skills` at it. It also disables the pstack plugin (see below) and saves its arguments to `.last-setup`.

`./teardown.sh` deletes every skill in `~/.agents/skills/` without installing anything.

## Switching to pstack

pstack comes from [chhoumann/t3-pstack](https://github.com/chhoumann/t3-pstack), installed as the `t3-pstack@t3-pstack` Claude Code plugin. Either pstack or this repo's skills are on, never both:

```bash
./pstack.sh on        # delete this repo's skills, enable the plugin
./pstack.sh off       # disable the plugin, rerun setup.sh with the saved arguments
./pstack.sh off personal,matt-like   # same, with other arguments
./pstack.sh status
```

A switch applies to new chats only.

Install the plugin once:

```bash
claude plugin marketplace add chhoumann/t3-pstack
claude plugin install t3-pstack@t3-pstack --scope user
./pstack.sh off   # or `on`; installing enables the plugin
```

Then run `./pstack.sh on`, open a new T3 thread and run `/t3-pstack:setup-pstack` to write `~/.config/t3-pstack/models.md`.

Update with `claude plugin marketplace update t3-pstack && claude plugin update t3-pstack@t3-pstack --scope user`.

## Sync into the Claude desktop app (Cowork)

This repo also doubles as a Claude plugin marketplace (`.claude-plugin/marketplace.json` + `.claude-plugin/plugin.json`), so Cowork can install the skills directly from GitHub and refresh them on demand — no manual re-upload needed.

One-time setup in Cowork:

1. Customize -> Plugins -> Add marketplace
2. Enter `UrosHCS/skills`
3. Install the `uroshcs-skills` plugin from that marketplace

After editing a `SKILL.md` or adding a new skill under `skills/<folder>/`, commit and push as usual, then click **Update** on the marketplace in Cowork (Customize -> Plugins) to pull the latest version. A new folder also has to be added to `skills` in `.claude-plugin/plugin.json`.
