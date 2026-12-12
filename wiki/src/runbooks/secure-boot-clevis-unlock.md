# Secure Boot and Clevis disk unlock (JosefDesktop)

JosefDesktop boots a lanzaboote-signed systemd-boot with its own Secure Boot keys. The LUKS root unlocks without a passphrase when both the TPM (PCR 7, Secure Boot state) and the Tang server on the live cluster (`http://10.250.20.1`) agree. The Tang side is documented in fleet: `docs/runbooks/Tang disk-unlock server.md`.

Config: `modules/hosts/JosefDesktop/secureboot.nix`, `modules/hosts/JosefDesktop/disk-unlock.nix`.

| LUKS slot | Unlocks with |
|---|---|
| 0 | Passphrase (1Password), always works |
| 1 | Clevis `sss` t=2: tpm2 PCR 7 + tang `10.250.20.1` |

## Unlock fails, passphrase prompt stays

The prompt always accepts the passphrase, Clevis runs next to it. After booting, find out why:

```fish
journalctl -b -o short-monotonic | grep -E 'clevis|DHCPv4 address|Network is Online|Switching root'
```

| Log line | Cause |
|---|---|
| `Error communicating with server http://10.250.20.1` | Tang down or unreachable (cluster, BGP, firewall), or the attempt ran before the DHCPv4 lease |
| `Unsealing jwk from TPM failed!` | PCR 7 changed (Secure Boot keys, dbx, Secure Boot off), see Rebind |
| `tpm2_...: command not found` | initrd lacks part of `tpm2-tools`: `boot.initrd.systemd.storePaths = [pkgs.tpm2-tools]` got lost |
| `Network is Online` before `DHCPv4 address` | `RequiredFamilyForOnline=ipv4` missing: the SLAAC address releases the target before Tang is reachable |

## Rebind after a Secure Boot change

PCR 7 changes when Secure Boot keys, dbx or the Secure Boot state change (ASUS BIOS updates often reset the keys, fwupd can update dbx). Firmware code itself is PCR 0 and not bound. After typing the passphrase once, re-seal the TPM part (Tang stays):

```fish
set c (nix build --no-link --print-out-paths nixpkgs#clevis^out)
sudo $c/bin/clevis luks regen -d /dev/disk/by-uuid/2de837ef-4574-4df6-868b-8c7bc3fbe047 -s 1
```

## Secure Boot setup (ASUS TUF GAMING B850-PLUS WIFI)

1. `sudo sbctl create-keys` before the first lanzaboote switch, then deploy and check `sudo sbctl verify`. Unsigned `EFI/nixos/kernel-*.efi` is expected: the signed stub checks them by hash.
2. BIOS: Boot → Secure Boot → Key Management → PK Management → Delete key. Not "Clear Secure Boot keys", that also drops the dbx.
3. In NixOS, `sbctl enroll-keys` refuses while the factory `KEK-*` and `db-*` efivars are immutable:

   ```fish
   sudo chattr -i /sys/firmware/efi/efivars/KEK-8be4df61-93ca-11d2-aa0d-00e098032b8c /sys/firmware/efi/efivars/db-d719b2cb-3d3a-4596-a3bc-dad00e67656f
   sudo sbctl enroll-keys --microsoft
   ```

   `--microsoft` is required: the RTX 5080 option ROM is Microsoft-signed, without it the GPU stays dark.
4. BIOS: OS Type "Windows UEFI mode". "Other OS" means Secure Boot is not enforced.

Undo: OS Type back to "Other OS", or restore the factory keys in Key Management.

## Binding from scratch

```fish
set c (nix build --no-link --print-out-paths nixpkgs#clevis^out)
sudo $c/bin/clevis luks bind -d /dev/disk/by-uuid/2de837ef-4574-4df6-868b-8c7bc3fbe047 sss '{"t":2,"pins":{"tpm2":{"pcr_ids":"7"},"tang":[{"url":"http://10.250.20.1"}]}}'
```

`clevis luks bind` reads options only before the pin name: a trailing `-y` is ignored and it prompts to trust the Tang key. Compare the shown signing key thumbprint with the `.jwk` attachment names in 1Password `tang-keys (tang-live)` before answering `y`.

Several Tang servers go in a nested `sss` with t=1. Listed flat next to tpm2 with t=2, two Tangs would unlock without the TPM.

## Verify

```fish
sudo $c/bin/clevis luks list -d /dev/disk/by-uuid/2de837ef-4574-4df6-868b-8c7bc3fbe047
echo ok | sudo $c/bin/clevis encrypt sss '<same config as the bind>' -y | sudo $c/bin/clevis decrypt
```

The second command prints `ok` only if both the TPM and Tang answer. To prove Tang is required, `sudo ip route add blackhole 10.250.20.1/32`, decrypt must fail, then `sudo ip route del blackhole 10.250.20.1/32`.
