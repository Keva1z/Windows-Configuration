# Roblox configuration

Configurations for Roblox.

## Roblox CDN Patch

Images in Roblox are stored on Amazon servers (tr.rbxcdn.com). Sometimes, your internet service provider’s default DNS servers—or even popular alternatives like 8.8.8.8, 1.1.1.1, or 77.88.8.8 - fail to resolve this address. As a result, icons for games (places) and friends may stop loading in the game.

We will enable the **DoH (DNS over HTTPS)** feature. It encrypts your DNS queries, protects against blocking, and helps images load faster. For a reliable server, we use **Quad9 (9.9.9.9)** or any other server that successfully resolves addresses.

### Step 1. Checking DNS-Server

To find out whether your chosen DNS is a suitable alternative, open Command Prompt **(CMD)** or PowerShell and enter:

```
nslookup tr.rbxcdn.com 9.9.9.9
```

_(You can substitute 9.9.9.9 with any other DNS that can be verified.)_

### Step 2. Configuring DNS in Windows 11

Key configuration details:

1. Change only the Alternate (Secondary) DNS server. Keep your usual DNS server (e.g., 8.8.8.8, 1.1.1.1, or 77.88.8.8) as the Primary one.
2. Make sure to enable DoH (see step 7 in the article). In the "Preferred DNS encryption" field (or "DNS over HTTPS" in newer versions of Windows 11), select "Automatic."
3. Save your changes.

### Step 3. Clear Cache

After configuration, be sure to clear the DNS cache via the command line:

```
ipconfig /flushdns
```
