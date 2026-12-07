# Fedora releases this package can stand in for fedora-repos on. The repo files
# only use $releasever, so one build can be tagged into any of these releases.
%global fvf_releases 44 45

Name:           fvf-repos
Version:        1.0
Release:        1%{?dist}
Summary:        Fedora-V Force package repositories

License:        MIT
URL:            https://github.com/fedora-riscv/fvf-repos
Source0:        %{url}/archive/v%{version}/%{name}-%{version}.tar.gz

BuildArch:      noarch

# Replaces fedora-repos, which fedora-release-common needs as fedora-repos(N)
Provides:       fedora-repos = %{version}-%{release}
%{lua:
for r in string.gmatch(rpm.expand("%{fvf_releases}"), "%d+") do
  print("Provides:       fedora-repos(" .. r .. ") = 1\n")
end
}
Conflicts:      fedora-repos

# the GPG keys stay in Fedora's package
Requires:       fedora-gpg-keys

%description
Repository definitions for Fedora-V Force systems, used instead of fedora-repos
(switch with "dnf swap fedora-repos fvf-repos"):

- fedora-riscv-koji: Fedora rebuilt for RISC-V on openkoji (f$releasever-build)
- fvf-tool: Fedora-V Force packages
- Fedora's own repositories, disabled because they carry no riscv64 packages


%prep
%autosetup


%build
# nothing to build


%install
install -d %{buildroot}%{_sysconfdir}/yum.repos.d
install -Dpm 0644 -t %{buildroot}%{_datadir}/dnf5/repos.d repos/*.repo


%check
# every repo file may only refer to the release through $releasever
! grep -nE '(^|[^$a-z])(f|fc|fedora-)?(4[0-9])([^0-9]|$)' repos/*.repo


%files
%license LICENSES/MIT.txt
%doc README.md
%dir %{_sysconfdir}/yum.repos.d
%dir %{_datadir}/dnf5/repos.d
%{_datadir}/dnf5/repos.d/*.repo


%changelog
* Mon Dec 07 2026 Guoguo <i@qwq.trade> - 1.0-1
- Initial package, replacing fedora-repos on Fedora 44 and 45
