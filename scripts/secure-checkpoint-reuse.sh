#!/usr/bin/env bash
# Sourced by build-package.sh after dependencies have been resolved.
secure_restore_checkpoint() {
    [[ "$TERMUX_ON_DEVICE_BUILD" == false && "$TERMUX_ARCH" == aarch64 &&
       "$TERMUX_PACKAGE_FORMAT" == debian && "$TERMUX_PACKAGE_LIBRARY" == bionic &&
       "$TERMUX_PREFIX" == /data/user/150/com.secure.termux/files/usr &&
       "$TERMUX_FORCE_BUILD" == false && "$TERMUX_DEBUG_BUILD" == false &&
       "$TERMUX_CONTINUE_BUILD" == false ]] || return 1
    # Host-tool packages must build their native tools. LLVM and libclc are
    # exceptions for these target-only consumers: Mesa builds its own host tools.
    if [[ "$TERMUX_PKG_HOSTBUILD" == true ]]; then
        case "$TERMUX_PKG_NAME" in libllvm|libclc|mesa) ;; *) return 1;; esac
    fi
    local n a f sub p="$TERMUX_PREFIX"
    local -a names=("$TERMUX_PKG_NAME") files=()
    for sub in "$TERMUX_PKG_BUILDER_DIR"/*.subpackage.sh; do
        [[ -f "$sub" ]] || continue
        n=$(basename "$sub" .subpackage.sh)
        names+=("$n")
    done
    # Require the main package and every declared subpackage; incomplete
    # families fall back to a source build, never a fabricated built marker.
    for n in "${names[@]}"; do
        f=
        for a in aarch64 all; do
            local candidate="$TERMUX_SCRIPTDIR/.secure-checkpoints/${n}_${TERMUX_PKG_FULLVERSION}_${a}.deb"
            if [[ -f "$candidate" ]] &&
                [[ "$(dpkg-deb -f "$candidate" Package)" == "$n" &&
                   "$(dpkg-deb -f "$candidate" Version)" == "$TERMUX_PKG_FULLVERSION" &&
                   "$(dpkg-deb -f "$candidate" Architecture)" == "$a" ]]; then
                f="$candidate"; break
            fi
        done
        [[ -n "$f" ]] || return 1
        files+=("$f")
    done
    # Static split is generated dynamically and may not exist.
    for a in aarch64 all; do
        f="$TERMUX_SCRIPTDIR/.secure-checkpoints/${TERMUX_PKG_NAME}-static_${TERMUX_PKG_FULLVERSION}_${a}.deb"
        if [[ -f "$f" ]]; then
            [[ "$(dpkg-deb -f "$f" Package)" == "$TERMUX_PKG_NAME-static" &&
               "$(dpkg-deb -f "$f" Version)" == "$TERMUX_PKG_FULLVERSION" &&
               "$(dpkg-deb -f "$f" Architecture)" == "$a" ]] || return 1
            files+=("$f"); break
        fi
    done
    for f in "${files[@]}"; do
        dpkg-deb --fsys-tarfile "$f" | tar -tf - | awk -v p="${p#/}" '
            {sub(/^\.\//,""); sub(/\/$/,""); if ($0=="" || $0=="." || $0==p || index($0,p "/")==1 || index(p,$0 "/")==1) next; bad=1}
            END {exit bad}' || return 1
    done
    for f in "${files[@]}"; do
        dpkg-deb --fsys-tarfile "$f" | tar -x --no-overwrite-dir --transform='s#^.$#data#' -C / ||
            termux_error_exit "Checkpoint extraction failed: $f"
    done
    echo "SECURE CHECKPOINT REUSE: $TERMUX_PKG_NAME@$TERMUX_PKG_FULLVERSION (${#files[@]} archives)"
    termux_add_package_to_built_packages_list "$TERMUX_PKG_NAME"
    # Existing finish function writes version markers for the whole family.
    termux_step_finish_build
}
