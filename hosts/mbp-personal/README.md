# MacBook bootstrap

The `mbp-personal` configuration targets Apple Silicon and the macOS user
`benjaminderksen`. It combines nix-darwin, Home Manager, and Homebrew.

## Bootstrap

### 1. Install Nix

```bash
curl --proto '=https' --tlsv1.2 -L https://nixos.org/nix/install | sh
```

Open a new terminal after installation.

```bash
export NIX_CONFIG='extra-experimental-features = nix-command flakes'
```

### 2. Clone the repository

```bash
mkdir -p ~/Repos
nix run nixpkgs#git -- clone https://github.com/BennyDeeDev/nix-config ~/Repos/nix-config
cd ~/Repos/nix-config
```

The configured rebuild aliases use this checkout path.

### 3. Sign in to the App Store

Sign in to the App Store with the account that owns the configured apps,
Xcode and Final Cut Pro.

Install and prepare full Xcode before the first switch, as described under
[Local models](#local-models). The oMLX Homebrew build needs its Metal compiler;
Command Line Tools alone are not sufficient.

### 4. Grant Terminal permissions

Run the first switch from Terminal.app. In **System Settings → Privacy &
Security**, enable these permissions for Terminal.app:

- **Full Disk Access**, for the `universalaccess` defaults.
- **App Management**, for Home Manager's application copies under
  `~/Applications/Home Manager Apps`.

Quit and reopen Terminal.app after changing permissions.

### 5. Apply the configuration

The first switch installs Homebrew before installing the configured
applications.
An existing standard Homebrew installation is migrated automatically, retaining
installed packages. The existing `homebrew.onActivation` settings still control
package updates and cleanup.

The flake tracks nix-darwin's `master` branch. Use the matching bootstrap
launcher:

```bash
sudo nix --extra-experimental-features 'nix-command flakes' \
  run github:nix-darwin/nix-darwin/master#darwin-rebuild -- \
  switch --flake ~/Repos/nix-config#mbp-personal
```

If activation reports conflicting files under `/etc`, follow
[Unexpected files in /etc](#unexpected-files-in-etc), then retry.

### 6. Enable Hammerspoon

Open Hammerspoon, grant it **Accessibility** permission under **System
Settings → Privacy & Security → Accessibility**, and enable **Launch at
Login** in its preferences.

The profile manages `~/.hammerspoon/init.lua`. Hammerspoon supplies directional
focus, the custom window layout, and application launchers; macOS handles the
native tiling and desktop shortcuts.

## Rebuild

After bootstrap, `darwin-rebuild` is installed:

```bash
sudo darwin-rebuild switch --flake ~/Repos/nix-config#mbp-personal
```

## Local models

Install full Xcode, not just Command Line Tools, from the App Store. Prepare
the Metal toolchain before rebuilding:

```bash
sudo xcode-select -s /Applications/Xcode.app/Contents/Developer
sudo xcodebuild -runFirstLaunch
xcodebuild -downloadComponent MetalToolchain
xcrun metal --version
```

After rebuilding, run `omlx start` and open <http://localhost:8000/admin>
to download models and manage settings in the dashboard.

### Paperless-AI MCP

These settings are manual, outside Nix. Install oMLX's optional MCP SDK;
Homebrew upgrades or reinstalls may require repeating this:

```bash
"$(brew --prefix omlx)/libexec/bin/python" -m pip install 'mcp>=2,<3'
```

In Paperless-AI, create a personal API key with **MCP** permission and the
document permissions you need. This is separate from the oMLX API key.
Create `~/.omlx/mcp.json` outside the repository, merging any existing servers:

```json
{
  "mcpServers": {
    "paperless-ai": {
      "transport": "streamable-http",
      "url": "https://docs.benjaminderksen.com/mcp",
      "headers": {
        "Authorization": "Bearer YOUR_PAPERLESS_PERSONAL_API_KEY"
      }
    }
  }
}
```

Restrict the file with `chmod 600 ~/.omlx/mcp.json`. In oMLX's
**Settings → Global Settings → MCP**, set **Config Path** to
`/Users/benjaminderksen/.omlx/mcp.json` and enable **Expose MCP Tools**.
Keep this MCP entry in oMLX, not OpenCode. Revoke replaced keys in Paperless-AI.

### Paperless audit prompts

Run Prompt 1 first, then Prompt 2 using its saved analyses.

#### Prompt 1 — Independent document analysis

```text
Independently analyze every document in Paperless-ngx, one document at a time.

Ignore existing metadata and classifications. Determine from the document itself:
- Correspondent: Actual issuing person or organization.
- Document type: True nature and purpose.
- Created date: Original document date.
- Title: Precise, concise and factual description.
- Tags: Which of the two relevant persons the document concerns. No other tags
  are permitted.
Think critically, consider alternative interpretations and support conclusions
with evidence. Record uncertainty rather than guessing.

For each document, save its ID, proposed metadata, supporting evidence,
reasoning and confidence.

Maintain persistent progress and analysis files. Resume interrupted work without
repeating completed analyses. Record and retry failures.

Process the entire archive without sampling or skipping documents.

Strictly read-only. Propose metadata but never apply changes to Paperless-ngx.
```

#### Prompt 2 — Metadata and taxonomy audit

```text
Audit the entire Paperless-ngx metadata structure using the independent document
analyses and existing metadata.

Discover recurring patterns and critically evaluate:
- Correspondents: Incorrect assignments, duplicates, aliases and naming inconsistencies.
- Document types: Incorrect classifications, redundant categories, missing types
  and inconsistent granularity.
- Created dates: Incorrect or unsupported dates.
- Titles: Accuracy, clarity and consistency.
- Tags: Correct assignment of the two relevant persons. No other tags are permitted.
Do not blindly trust existing metadata or independent findings. Resolve
discrepancies using evidence and archive-wide context.

Process one metadata dimension at a time. Maintain persistent progress and
reconciliation files. Resume interrupted work without repeating completed
analyses.

For every proposed change, record the affected document IDs, existing values,
proposed values, reasoning, evidence and confidence.

Preserve correct metadata. Flag unresolved uncertainties for manual review.

Produce a consolidated report containing proposed document-level corrections and
archive-level structural improvements.

Strictly read-only. Propose changes but never execute them. Do not create,
update, merge or delete anything in Paperless-ngx.
```

## Shortcuts

**Hyper** means **Control + Option + Command** on macOS and
**Control + Alt + Meta** on KDE.

| Shortcut | KDE | macOS |
| --- | --- | --- |
| Hyper + H/J/K/L | Focus window west/south/north/east | Focus nearest window west/south/north/east |
| Hyper + Shift + H/J/K/L | Tile left/bottom/top/right | Native tile left/bottom/top/right |
| Hyper + M | Maximize | Native Fill |
| Hyper + C | — | Native Center |
| Hyper + R | — | Native Return to Previous Size |
| Hyper + W | Overview | Mission Control |
| Hyper + D | Show Desktop | Show Desktop |
| Hyper + G | Edit Tiles | Center active window at 80% width, full height |
| Hyper + T | Launch Konsole | Open a new Terminal.app window |
| Hyper + F | Launch Dolphin | Open a new Finder window |
| Hyper + P | Launch KeePassXC | Launch KeePassXC |
| Hyper + , | Launch System Settings | Launch System Settings |
| Hyper + S | Launch System Monitor | Launch Activity Monitor |

Apple's Fn + Control window shortcuts remain available.

## Troubleshooting

### Stale direnv hook after rebuilding

An existing shell can retain a direnv hook pointing to a removed Nix store
path. If `_direnv_hook` reports `no such file or directory`, open a new
terminal tab or replace the current shell:

```bash
exec zsh -l
```

Home Manager's generated shell configuration references the current direnv
package; no additional rebuild is needed.

### Unexpected files in /etc

nix-darwin will not overwrite unmanaged files. Back up only the paths named
in its error. For example:

```bash
sudo mv /etc/nix/nix.conf /etc/nix/nix.conf.before-nix-darwin
sudo mv /etc/bashrc /etc/bashrc.before-nix-darwin
sudo mv /etc/zprofile /etc/zprofile.before-nix-darwin
sudo mv /etc/zshrc /etc/zshrc.before-nix-darwin
```

Then rerun the switch command.

### Home Manager app-copy failures

If `rsync` hangs or reports `Permission denied` under
`~/Applications/Home Manager Apps`, quit the copied applications first.
A failed App Management probe can leave root-owned bundle files.

After checking the Terminal permissions above, remove the Home Manager app
copies and retry the rebuild:

```bash
sudo /bin/rm -rf "$HOME/Applications/Home Manager Apps"
```

Home Manager recreates these copies during activation. Apps in `/Applications`
and the Nix store are unaffected.
