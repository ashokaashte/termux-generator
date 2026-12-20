#!/usr/bin/env bash
set -euo pipefail
prefix=data/user/150/com.secure.termux/files/usr
out=secure-folder-repo
mkdir -p "$out/pool"
shopt -s nullglob
packages=(termux-packages-main/output/*.deb)
(("${#packages[@]}" > 0)) || { echo "No built packages found"; exit 1; }
for deb in "${packages[@]}"; do
  arch=$(dpkg-deb -f "$deb" Architecture)
  [[ "$arch" == aarch64 || "$arch" == all ]] || continue
  if ! dpkg-deb --fsys-tarfile "$deb" | tar -tf - | awk -v p="$prefix" '
    { sub(/^\.\//,""); sub(/\/$/,""); if ($0=="" || $0==".") next;
      if ($0==p || index($0,p "/")==1 || index(p,$0 "/")==1) next;
      bad=1; print "Unexpected archive path: " $0 > "/dev/stderr" }
    END { exit bad }'; then
    echo "Rejected $deb"; exit 1
  fi
  cp "$deb" "$out/pool/"
done
for pkg in nano curl git; do
  found=0
  for deb in "$out"/pool/*.deb; do
    if [[ "$(dpkg-deb -f "$deb" Package)" == "$pkg" ]]; then found=1; break; fi
  done
  ((found)) || { echo "Missing $pkg"; exit 1; }
done
cd "$out"
apt-ftparchive packages pool > Packages
gzip -n -c Packages > Packages.gz
apt-ftparchive release . > Release
# Test artifact only: do not publish or trust until reviewed and signed.
