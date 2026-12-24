# Changelog

## 0.5.0

### Changed
- **New look**: calm rounded panels, clearer text and line icons, with red kept for what's active. Interface text uses a plain sans font; commands and output stay monospace. The scanlines and text glow are gone.
- Commands wrap between words instead of in the middle of them.
- The Log tab is no longer cut off, and the top bar fits narrower windows.

### Fixed
- **Pasting into the terminal** no longer comes out garbled or offset from the prompt. Ctrl+V's own keypress was reaching zsh as ^V ("type the next key literally"), and the shell was told it was an old 8-colour `xterm-color` terminal; it's now `xterm-256color` with truecolor. The terminal also re-measures once its font loads.
- Right-click in the terminal pastes when nothing is selected.
- **Each box remembers its own target.** Switching box used to keep the previous box's IP and domain, so a command could go to the wrong machine. The open box keeps the target you had; other existing boxes start empty until you set theirs once.
- Choosing "no box" in the box list now really leaves the box; before, notes kept saving to the old one.
- Creds, notes, checklist and log are saved safely: a crash mid-save can't leave a half-written file, and a damaged file is set aside as `*.broken-…` instead of being overwritten.
- Reloading the window no longer lets the old terminal's exit close the new one.
- Closing the window while a terminal is still printing no longer risks an error.
- The checklist progress bar shows real progress; it always looked full.
- Kerbrute's install hint is a command that works.
- Service versions with `&` and similar characters show correctly in the map and reports.

### Added
- **Works without a box** — with no box picked (HTB Academy lessons, practice), Notes, Loot, Creds, Checklist and the command Log all work and save to a shared scratch space instead of being locked. Output, Map and Report still need a box.
- Right-click in the terminal copies the selection; copying now shows a "Copied" toast.
- **Attack Map** — a full-window view (◈ MAP in the top bar, or Ctrl+Shift+M) that draws the whole box as a tree so you can see where you are and where to go next. It's all derived from the box's nmap scans, its command log and the files those commands wrote, so it fills in by itself as you work — nothing extra to maintain.
  - **Target → ports → steps → findings.** The target is the root; each open port (service + version) branches off it; every command you ran branches off the port it acts on; and what each command *found* branches off the command.
  - **Findings are parsed from each step's output:** ffuf / gobuster / feroxbuster discovered paths (interesting ones — admin, upload, `.git`, … — float to the top and glow), whatweb technologies, wpscan and nikto findings, nmap `--script vuln` hits, and SMB shares. 
  - **Objective lane** — your box's goals (user flag, foothold, privesc, root/admin) sit off the root and light up green as you tick them off in the CHECK tab.
  - **Click any node to inspect it and act:** a port lists the next steps for that service (click one to send it to the terminal) and aims the playbook at it; a step shows its full command with *run again*; a finding offers *copy* and a prefilled deeper scan (curl / ffuf under that path).
  - Each logged command finds its port automatically: an explicit `:PORT` in a URL wins; otherwise the tool points at a service (`smbclient` → SMB, `wpscan` → http, `ldapsearch` → LDAP, …). Whole-host scans like plain nmap, and anything that can't be placed, sit under a **host** node.

## 0.4.1

### Fixed
- **Terminal in the AppImage** — the built-in terminal no longer inherits the AppImage launcher's environment.
  - `ARGV0` made zsh start every command under the AppImage's name: mise failed with "not a valid shim", and oh-my-zsh updates and git broke in restricted mode.
  - `LD_LIBRARY_PATH` and `PATH` pointed into the AppImage, so tools could load its bundled libraries instead of the system's.
  - Cleaned once at startup, so every program Red Dash starts (terminals, tool checks, clipboard) gets a clean environment.

## 0.4.0

### Added
- **Cyber HUD look** — neon glow, glass panels, HUD corner brackets, angled inputs, drifting grid backdrop, faint CRT scanlines, boot-up animation. **FX** button in the status bar switches the effects off (remembered); `prefers-reduced-motion` is respected.
- **Ports bar** — open TCP ports from the box's nmap XML output fill `{PORTS}` automatically and update live while a scan runs. Type your own list to override; **AUTO** switches back.
- **Creds tab** — store user / password / NT hash / note per box. Click a cred to put it in use: `<user>` `<pass>` `<hash>` fill across the playbook, and the terminal header shows who you are acting as.
  - Passwords are masked in the playbook and cred list; values are shell-quoted when inserted, so special characters (`$`, `'`, `` ` ``, spaces) arrive intact.
  - `LM:NT` pairs are accepted — `<hash>` uses the NT half.
- Playbook: pass-the-hash commands (netexec, impacket psexec / secretsdump, evil-winrm), netexec WinRM login and password spray.
- **Toolbox** (⚒ in the top bar):
  - *Reverse shell generator* — pick a type (bash, nc, python3, php, perl, ruby, socat, PowerShell + base64…); LHOST prefills from your VPN IP, LPORT defaults to 4444. Copy or send straight to the terminal, with the matching listener line.
  - *Hash identifier* — paste a hash, get the likely type with the `hashcat -m` mode and `john --format`, and a one-click **crack** command. Knows MD5/NTLM/LM, the SHA family, bcrypt, *crypt, Kerberos (roast / AS-REP), NetNTLMv2, MySQL and more.
- **Checklist tab** — each box starts with a default HTB/THM flow (recon → foothold → privesc → flags). Tick steps off (progress bar + a badge on the tab), add your own, or reset to the default.
- **Terminal tabs** — run several terminals per box (scan in one, listener in another, shell in a third). **+** or Ctrl+Shift+T opens one, Ctrl+Shift+W closes it; closing the last always leaves one. Only the active tab follows a box switch.
- **Command log** (LOG tab) — records the commands you run from the playbook and toolbox, with timestamps. Click one to run it again, or clear the log. Feeds the report.
- **Report export** (⎙ in the top bar) — turns a box (target, services from nmap, checklist, credentials, command log, notes, loot, output files) into a **Markdown**, **HTML** or **PDF** write-up, saved into the box folder. Handy for HTB/THM write-ups and your portfolio.
- Playbook grew to 74 commands: Active Directory (kerbrute, BloodHound, ldapdomaindump, Kerberos TGT, user/policy dumps), Linux & Windows privesc (sudo -l, SUID, capabilities, linpeas/winPEAS, whoami /priv), and pivoting (SSH SOCKS, sshuttle, chisel, ligolo).

- **Downloads**: AppImage and .deb packages, built by GitHub Actions and attached to each release. Installed builds keep data in `~/.config/red-dash`.
- App icon, demo GIF, new README.

### Fixed
- Switching box while a playbook command sat un-run at the prompt glued `cd "<box>"` onto it and **ran it** with junk arguments. The prompt line is now cleared first.

### Changed
- Electron 45.2.1 → 45.3.1.
- `package.json` license corrected to MIT (matches LICENSE); added repository field.

## 0.3.0
- Dependency upgrades, sandboxed UI with strict CSP, tactical HUD facelift.
