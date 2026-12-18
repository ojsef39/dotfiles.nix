# macOS: SMB shares keep asking for the password

## Problem

Finder prompts for credentials on every connect to an SMB share, even after
"Remember this password in my keychain" was ticked.

NetAuthSysAgent looks up an internet password item (`ptcl` `smb `) by server, path
and account, all exact matches:

- `path` is the share path without a leading slash (`share/subdir`). An item without a
  path does not match a URL with one, so one item per share is needed.
- `acct` must equal the user in the mount URL. Finder sidebar entries store the URL
  with the user (`smb://user@server/share/subdir`), without the domain. A password
  saved from the dialog as `DOMAIN\user` is stored under that account and never
  matches. Saving again through the dialog only updates the password, the account
  stays.

## Diagnose

Click the sidebar entry, cancel the prompt, then:

```fish
log show --last 2m --info --predicate 'process BEGINSWITH "NetAuth" OR process == "mount_smbfs"' | grep -E 'URL =|Keychain'
```

`URL = smb://user@server/...` shows the account and path used for the lookup.
`Unable to find matching items -25300` means no item matched; `-25308` means one
matched but access was denied.

List the stored items (attributes only, no passwords):

```fish
security dump-keychain | grep -B 16 '"srvr"<blob>="SERVER' | grep -E 'acct|path|mdat'
```

Keychain Access and the Passwords app show neither path nor the exact account.

## Fix

Delete the mismatched items and add one per share under the URL's account:

```fish
security delete-internet-password -s SERVER -a 'DOMAIN\user' -p 'share/subdir'
for p in share1/subdir share2/subdir
    security add-internet-password -s SERVER -a user -r 'smb ' -p $p -T /System/Library/CoreServices/NetAuthAgent.app -T /System/Library/CoreServices/NetAuthAgent.app/Contents/MacOS/NetAuthSysAgent -w
end
```

`-w` without a value prompts for the password. The second `-T` is needed because the
lookup runs in NetAuthSysAgent, not NetAuthAgent.
