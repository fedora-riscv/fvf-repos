# fvf-repos

Repository definitions for Fedora-V Force systems. It replaces `fedora-repos`:
it provides `fedora-repos(N)` for every release in `%fvf_releases` (what
`fedora-release-common` requires) and conflicts with `fedora-repos`. The GPG
keys still come from Fedora's `fedora-gpg-keys`.

| Repo id | Enabled | Source |
|---|---|---|
| `fedora-riscv-koji` | yes | openkoji `f$releasever-build` |
| `fvf-tool` | yes | openkoji `fvf-tool` (FVF packages), `skip_if_unavailable` |
| `fedora`, `updates`, `updates-testing`, `fedora-cisco-openh264` (+ debuginfo/source) | no | Fedora mirrors, kept so the usual repo ids exist |

The files go to `/usr/share/dnf5/repos.d/`. A file in `/etc/yum.repos.d/` that
defines the same repo id overrides it.

## One build for every release

The repo files refer to the release only through `$releasever` (`%check`
enforces it), and the `fedora-repos(N)` provides cover all of
`%fvf_releases`. Build once and tag the same build into each release; add a
release by appending it to `%fvf_releases`.

Fedora 44 keeps its keys in `/etc/pki/rpm-gpg`, Fedora 45 in
`/usr/share/pki/rpm-gpg`, so `gpgkey` lists both.

## Switching

```
dnf swap fedora-repos fvf-repos     # existing system
dnf swap fvf-repos fedora-repos     # back to Fedora's
```

Image builds install `fvf-repos` together with the base system.

## Building

```
make rpm lint test
```

## License

MIT, see `LICENSES/MIT.txt`. The Fedora repo files come from
[fedora-repos](https://src.fedoraproject.org/rpms/fedora-repos) (MIT), via
[fedora-riscv/fedora-repos](https://github.com/fedora-riscv/fedora-repos).
