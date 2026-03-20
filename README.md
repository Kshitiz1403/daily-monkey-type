# Daily MonkeyType Enforcement

A macOS system that forces you to complete a MonkeyType test every day.

View on GitHub: [Kshitiz1403/daily-monkey-type](https://github.com/Kshitiz1403/daily-monkey-type)

## How it works

1. Polls MonkeyType API every 30 minutes
2. Checks if you've completed a test **today**
3. If not, opens `https://monkeytype.com` in your browser
4. Shows a notification that won't go away until you complete it

## Installation

```bash
# Clone the repository
git clone https://github.com/Kshitiz1403/daily-monkey-type.git
cd daily-monkey-type

# Run install (copies to ~/bin/monkeytype and sets up launchd)
./install.sh
```

## Setup

The installer copies files to `~/bin/monkeytype/`. Update your Ape Key there:

1. Go to https://monkeytype.com/account
2. Scroll to "Ape Keys" section
3. Click "Generate new key"
4. Copy the key
5. Paste it into `~/bin/monkeytype/config.json`:

```json
{
  "apeKey": "apekey_xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
}
```

## Usage

The system runs automatically in the background.

- **Every 30 minutes**: Checks if you've done a test today
- **If not completed**: Opens monkeytype.com and shows notification
- **Once completed**: Won't bother you for the rest of the day

## Manual check

Test the script manually:

```bash
~/bin/monkeytype/check_monkeytype.sh
```

### Update Ape Key

Edit the installed config file:
```bash
nano ~/bin/monkeytype/config.json
# or
open -e ~/bin/monkeytype/config.json
```

Then reload the agent:
```bash
launchctl unload ~/Library/LaunchAgents/com.monkeytype.daily-check.plist
launchctl load ~/Library/LaunchAgents/com.monkeytype.daily-check.plist
```

## View logs

```bash
tail -f ~/Library/Logs/monkeytype-check.log
```

## Uninstall

```bash
launchctl unload ~/Library/LaunchAgents/com.monkeytype.daily-check.plist
rm ~/Library/LaunchAgents/com.monkeytype.daily-check.plist
```

## Troubleshooting

**No Ape Key error**: Edit `~/bin/monkeytype/config.json` and reload the agent

**Check status**: Run `launchctl list | grep monkeytype` to see if the agent is running

**Logs not updating**: Check `~/Library/Logs/monkeytype-check.log`

**Completely reinstall**:
```bash
# Stop agent
launchctl unload ~/Library/LaunchAgents/com.monkeytype.daily-check.plist

# Re-run install
cd daily-monkey-type
./install.sh
```

## License

MIT License - feel free to use and modify!

