# [lima](https://github.com/lima-vm/lima) based conding agent VM config

Creating a lima vm for coding agents.

MicroVM based methods are better.

## Usage
- Spin it up: `limactl start ~/agt/lima.yaml --name agt && limactl shell agt`
- Throw it away: `limactl stop agt && limactl delete agt`
- Take a snapshot: [TODO]

Wrapper with ssh-agent forwarding:
- `./start_agent.sh <vm_name>` to start the VM with ssh-agent forwarding
- The rest operations (create/shell/stop/delete) do not need wrapping

## Shared agent instructions and skills

Edit `~/agt/dotfiles/AGENTS.md` on the host and put each skill under
`~/agt/dotfiles/.agents/skills/<name>/SKILL.md`. Use `name` and `description`
frontmatter for portable skills. The read-only mount makes the same files
available inside the VM and keeps them across VM recreation.

| Tool | Global instructions in the VM | Global skills in the VM |
| --- | --- | --- |
| Codex | `~/.codex/AGENTS.md` | `~/.agents/skills/` |
| Claude Code | `~/.claude/CLAUDE.md` | `~/.claude/skills/` |
| Antigravity CLI (`agy`) | `~/.gemini/config/AGENTS.md` | `~/.agents/skills/` |
| Pi | `~/.pi/agent/AGENTS.md` | `~/.agents/skills/` |

User provisioning links only these resources, not credentials or sessions.
For an existing VM, run `limactl shell agt bash /opt/bootstrap/link-agent-resources.sh`
from the host once the updated files are visible in the mounts. The script
leaves existing files and directories in place and warns on conflicts. Merge
anything you want to keep into the host sources, move the old VM paths aside,
and rerun the script. Start a fresh agent session after changes (or use
`/reload` in Pi).

## Functional requirements
- idempotent environment initialization
    - [ ] fixed version of base image link
    - [ ] tool/software management (maybe mise/aqua?)
    - [ ] re-run guards
- folder sharing with proper rights
- network isolation
    - [ ] inbound/outbound control
    - [x] unreachable ipv4 host
    - [ ] unreachable ipv6 host
- ssh key forwarding
    - [x] SSH_AUTH_SOCK
- credential management
    - [ ] safely pass in ENV credentials such as API keys

## Known issues
- `limactl shell <vm>` might take ~5 seconds, which is slow
- mounted folder might be lost if files on host are changed during e.g. git checkouts

## Safety issues

Secret management:
- change `./secret` to `700` and all files under it to `600`

