# 🔒 Security & Privacy Guide

## Important: Protecting Your Personal Information

This dotfiles repository is designed to be **safely shareable** without exposing private information. The `.gitignore` file is configured to prevent committing sensitive data.

## What's Protected by .gitignore

### 🔑 Keys & Credentials
- SSH keys (`id_rsa`, `id_ed25519`, etc.)
- GPG keys
- API keys and tokens
- Password files
- Cloud provider credentials (AWS, Azure, etc.)

### 👤 Personal Information
- Bash history (contains all commands you've run)
- Email addresses and contacts
- Location data
- Personal aliases

### 📡 SDR Data
- Recorded signals (`.wav`, `.iq`, `.raw` files)
- Aircraft/ship tracking data
- GPS coordinates (`.kml`, `.gpx`)
- SDR++ config with your specific settings

### 🌐 Network Information
- WiFi credentials
- Bluetooth pairings
- Network connection details

## Before Sharing Your Dotfiles

### Check for Sensitive Data

```bash
# Review what would be committed
git status

# Check for accidentally staged files
git ls-files

# Search for potential secrets
grep -r "password" .
grep -r "api_key" .
grep -r "token" .
```

### Clean Before Committing

```bash
# Remove bash history
rm ~/.bash_history

# Clear command history
history -c

# Check for personal notes
find . -name "*.personal" -o -name "*.local" -o -name "*private*"
```

## What's Safe to Commit

✅ **Configuration files** - Dotfiles themselves (Sway, Neovim, Tmux, etc.)  
✅ **Installation scripts** - Setup scripts  
✅ **Documentation** - README, guides, references  
✅ **Key bindings** - Your keyboard shortcuts  
✅ **Color schemes** - Themes and appearance  

## What Should NEVER Be Committed

❌ **SSH/GPG keys** - These authenticate you  
❌ **Bash history** - Contains all your commands  
❌ **API tokens** - Used for authentication  
❌ **WiFi passwords** - Network credentials  
❌ **Personal documents** - Emails, notes, TODO lists  
❌ **SDR recordings** - Can be large and contain identifying info  
❌ **Location data** - GPS tracks from ADS-B/AIS  

## Sanitizing Existing Commits

If you've already committed sensitive data:

```bash
# Remove a file from all history (DANGEROUS!)
git filter-branch --force --index-filter \
  "git rm --cached --ignore-unmatch path/to/sensitive/file" \
  --prune-empty --tag-name-filter cat -- --all

# Or use BFG Repo-Cleaner (easier)
bfg --delete-files sensitive-file.txt
git reflog expire --expire=now --all
git gc --prune=now --aggressive

# Force push (rewrites history)
git push origin --force --all
```

⚠️ **Warning:** This rewrites history. Coordinate with collaborators!

## Setting Up Your Own Fork

### Initial Setup

```bash
# Clone the dotfiles
git clone https://github.com/yourusername/uconsole-dotfiles.git
cd uconsole-dotfiles

# Add personal files to .gitignore
echo "bash/.bash_history" >> .gitignore
echo "personal_notes.txt" >> .gitignore

# Create a local branch for personal stuff
git checkout -b personal
```

### Keep Personal Config Separate

**Option 1: Local overrides**
```bash
# Create local config files (already gitignored)
touch bash/.local_aliases
touch nvim/.config/nvim/local.lua

# Source them in main config
# In .bashrc: [ -f ~/.local_aliases ] && source ~/.local_aliases
```

**Option 2: Separate private branch**
```bash
# Never push this branch!
git checkout -b private-config

# Add personal stuff here
# Don't merge into main
```

**Option 3: Separate private repo**
```bash
# Keep sensitive config in a private repository
git clone git@github.com:yourusername/private-dotfiles.git ~/dotfiles-private

# Symlink specific private files
ln -s ~/dotfiles-private/private-aliases ~/.local_aliases
```

## Git Hooks for Safety

Create `.git/hooks/pre-commit`:

```bash
#!/bin/bash
# Pre-commit hook to check for sensitive data

# Check for common sensitive patterns
if git diff --cached | grep -iE "(password|api_key|token|secret)"; then
    echo "❌ Potential sensitive data detected!"
    echo "Review changes carefully before committing."
    exit 1
fi

# Check for SSH keys
if git diff --cached | grep -E "BEGIN (RSA|OPENSSH) PRIVATE KEY"; then
    echo "❌ SSH key detected! DO NOT COMMIT!"
    exit 1
fi

echo "✅ Pre-commit checks passed"
exit 0
```

Make it executable:
```bash
chmod +x .git/hooks/pre-commit
```

## Regular Security Checks

### Monthly Audit

```bash
# 1. Check what's tracked
git ls-files | grep -E "(history|password|key|token)"

# 2. Check file sizes (SDR recordings can be huge)
find . -type f -size +10M

# 3. Review recent commits
git log --stat -5

# 4. Check for secrets in history
git log -p | grep -iE "(password|api_key|token)"
```

### Before Pushing to Public Repo

```bash
# Final check before push
git diff origin/main..main --name-only

# Review each changed file
git diff origin/main..main

# Make sure .gitignore is up to date
git status
```

## SSH Key Management

### Generate Keys Properly

```bash
# Generate new SSH key (don't commit!)
ssh-keygen -t ed25519 -C "your_email@example.com"

# Location will be ~/.ssh/id_ed25519 (already gitignored)
```

### Add to GitHub/GitLab

```bash
# Copy public key (safe to share)
cat ~/.ssh/id_ed25519.pub

# Add to GitHub: Settings → SSH Keys
```

## GPG Signing (Optional but Recommended)

```bash
# Generate GPG key
gpg --full-generate-key

# Get your key ID
gpg --list-secret-keys --keyid-format LONG

# Configure Git to sign commits
git config --global user.signingkey YOUR_KEY_ID
git config --global commit.gpgsign true
```

## Environment Variables

Keep secrets in environment variables, not config files:

```bash
# In ~/.bashrc or ~/.bash_profile (gitignored)
export OPENWEATHER_API_KEY="your-key-here"
export GITHUB_TOKEN="your-token-here"

# Use in scripts
curl "https://api.openweathermap.org/data/2.5/weather?q=Milwaukee&appid=$OPENWEATHER_API_KEY"
```

## SDR Privacy Considerations

### ADS-B/AIS Data
- Aircraft/ship positions can reveal your location
- Don't commit tracking databases
- Be careful sharing screenshots with coordinates

### Recording Best Practices
```bash
# Store recordings outside the repo
mkdir ~/sdr-recordings  # Not in dotfiles!

# Or gitignore them
echo "*.wav" >> .gitignore
echo "*.iq" >> .gitignore
```

## Emergency: I Committed Something Sensitive!

### If not yet pushed:
```bash
# Undo last commit, keep changes
git reset HEAD~1

# Remove from staging
git reset HEAD path/to/file

# Delete the file
rm path/to/file

# Add to .gitignore
echo "path/to/file" >> .gitignore

# Commit again (cleanly)
git add .
git commit -m "Update configs (removed sensitive data)"
```

### If already pushed to public repo:
1. **Rotate all exposed credentials immediately**
2. **Change passwords**
3. **Regenerate API keys**
4. **Create new SSH keys**
5. **Consider the repo compromised**
6. **Use git-filter-branch or BFG to clean history**
7. **Contact GitHub support to remove from cache**

## Resources

- [GitHub: Removing sensitive data](https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/removing-sensitive-data-from-a-repository)
- [BFG Repo-Cleaner](https://rtyley.github.io/bfg-repo-cleaner/)
- [git-secrets](https://github.com/awslabs/git-secrets)
- [truffleHog](https://github.com/trufflesecurity/trufflehog)

## Quick Checklist

Before pushing to public:
- [ ] Check `git status` for unexpected files
- [ ] Review `.gitignore` is comprehensive
- [ ] No bash history committed
- [ ] No SSH/GPG keys
- [ ] No API tokens or passwords
- [ ] No personal documents
- [ ] No large SDR recordings
- [ ] No network credentials
- [ ] Run pre-commit hook

**Stay safe! Your privacy matters.** 🔒
