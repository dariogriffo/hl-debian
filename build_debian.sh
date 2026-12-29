hl_VERSION=$1
BUILD_VERSION=$2
ARCH=${3:-amd64}  # Default to amd64 if no architecture specified

if [ -z "$hl_VERSION" ] || [ -z "$BUILD_VERSION" ]; then
    echo "Usage: $0 <hl_version> <build_version> [architecture]"
    echo "Example: $0 0.36.8 1 arm64"
    echo "Example: $0 0.36.8 1 all    # Build for all architectures"
    echo "Supported architectures: amd64, arm64, all"
    exit 1
fi

# Function to map Debian architecture to the hl release asset name.
# The gnu builds link only glibc (>= 2.18) and libgcc_s, which every suite has.
get_hl_release() {
    local arch=$1
    case "$arch" in
        "amd64")
            echo "hl-linux-x86_64-gnu"
            ;;
        "arm64")
            echo "hl-linux-arm64-gnu"
            ;;
        *)
            echo ""
            ;;
    esac
}

# hl has no man page or completion files in its tarballs: it prints them
# itself (--man-page, --shell-completions). They don't depend on the
# architecture, so generate them once with the amd64 binary, which runs on
# the amd64 build host (there is no qemu for the arm64 one).
generate_extras() {
    local gen="hl-gen"
    rm -rf "$gen" hl-extras
    mkdir -p "$gen" hl-extras
    if ! wget -q "https://github.com/pamburus/hl/releases/download/v${hl_VERSION}/hl-linux-x86_64-gnu.tar.gz" -O "$gen/hl.tar.gz"; then
        echo "❌ Failed to download the amd64 binary to generate the man page"
        return 1
    fi
    tar -xf "$gen/hl.tar.gz" -C "$gen" && rm -f "$gen/hl.tar.gz"
    [ -f "$gen/hl" ] || { echo "❌ Unexpected tarball layout: $gen/hl not found"; return 1; }
    "$gen/hl" --man-page > hl-extras/hl.1 &&
    "$gen/hl" --shell-completions bash > hl-extras/hl.bash &&
    "$gen/hl" --shell-completions fish > hl-extras/hl.fish &&
    "$gen/hl" --shell-completions zsh > hl-extras/_hl || return 1
    for f in hl.1 hl.bash hl.fish _hl; do
        [ -s "hl-extras/$f" ] || { echo "❌ hl-extras/$f is empty"; return 1; }
    done
    rm -rf "$gen"
}

# Function to build for a specific architecture
build_architecture() {
    local build_arch=$1
    local hl_release

    hl_release=$(get_hl_release "$build_arch")
    if [ -z "$hl_release" ]; then
        echo "❌ Unsupported architecture: $build_arch"
        echo "Supported architectures: amd64, arm64"
        return 1
    fi

    echo "Building for architecture: $build_arch using $hl_release"

    # Clean up any previous builds for this architecture
    rm -rf "$hl_release" || true
    rm -f "${hl_release}.tar.gz" || true

    # Download and extract the hl binary for this architecture
    if ! wget "https://github.com/pamburus/hl/releases/download/v${hl_VERSION}/${hl_release}.tar.gz"; then
        echo "❌ Failed to download hl binary for $build_arch"
        return 1
    fi

    # hl tarballs hold a single file, hl, at the top level
    mkdir -p "$hl_release"
    if ! tar -xf "${hl_release}.tar.gz" -C "$hl_release"; then
        echo "❌ Failed to extract hl binary for $build_arch"
        return 1
    fi

    rm -f "${hl_release}.tar.gz"

    if [ ! -f "$hl_release/hl" ]; then
        echo "❌ Unexpected tarball layout: $hl_release/hl not found"
        return 1
    fi

    # One package for every suite: upstream ships one binary per architecture.
    # The fixed ~griffo keeps it below a distro's own build of the same version.
    FULL_VERSION="$hl_VERSION-${BUILD_VERSION}~griffo_${build_arch}"
    echo "  Building $FULL_VERSION"

    if ! docker build . -t "hl-$build_arch" \
        --build-arg hl_VERSION="$hl_VERSION" \
        --build-arg BUILD_VERSION="$BUILD_VERSION" \
        --build-arg FULL_VERSION="$FULL_VERSION" \
        --build-arg ARCH="$build_arch" \
        --build-arg HL_RELEASE="$hl_release"; then
        echo "❌ Failed to build Docker image for $build_arch"
        return 1
    fi

    id="$(docker create "hl-$build_arch")"
    if ! docker cp "$id:/hl_$FULL_VERSION.deb" - > "./hl_$FULL_VERSION.deb"; then
        echo "❌ Failed to extract .deb package for $build_arch"
        return 1
    fi
    docker rm "$id" >/dev/null || true

    if ! tar -xf "./hl_$FULL_VERSION.deb"; then
        echo "❌ Failed to extract .deb contents for $build_arch"
        return 1
    fi

    # Clean up extracted directory
    rm -rf "$hl_release" || true

    echo "✅ Successfully built for $build_arch"
    return 0
}

if ! generate_extras; then
    exit 1
fi

# Main build logic
if [ "$ARCH" = "all" ]; then
    echo "🚀 Building hl $hl_VERSION-$BUILD_VERSION for all supported architectures..."
    echo ""

    # All supported architectures (upstream publishes x86_64 and arm64 only)
    ARCHITECTURES=("amd64" "arm64")

    for build_arch in "${ARCHITECTURES[@]}"; do
        echo "==========================================="
        echo "Building for architecture: $build_arch"
        echo "==========================================="

        if ! build_architecture "$build_arch"; then
            echo "❌ Failed to build for $build_arch"
            exit 1
        fi

        echo ""
    done

    echo "🎉 All architectures built successfully!"
    echo "Generated packages:"
    ls -la hl_*.deb
else
    # Build for single architecture
    if ! build_architecture "$ARCH"; then
        exit 1
    fi
fi

rm -rf hl-extras
