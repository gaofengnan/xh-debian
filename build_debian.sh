xh_VERSION=$1
BUILD_VERSION=$2
ARCH=${3:-amd64}  # Default to amd64 if no architecture specified

if [ -z "$xh_VERSION" ] || [ -z "$BUILD_VERSION" ]; then
    echo "Usage: $0 <xh_version> <build_version> [architecture]"
    echo "Example: $0 0.26.3 5 arm64"
    echo "Example: $0 0.26.3 5 all    # Build for all architectures"
    echo "Supported architectures: amd64, arm64, armhf, all"
    exit 1
fi

# Function to map Debian architecture to upstream's release tarball
get_xh_release() {
    local arch=$1
    case "$arch" in
        "amd64") echo "xh-v${xh_VERSION}-x86_64-unknown-linux-musl" ;;
        "arm64") echo "xh-v${xh_VERSION}-aarch64-unknown-linux-musl" ;;
        "armhf") echo "xh-v${xh_VERSION}-arm-unknown-linux-gnueabihf" ;;
        *)       echo "" ;;
    esac
}

# Upstream's amd64 and arm64 builds are static musl binaries (no Depends).
# The armhf build links glibc dynamically; its floor, measured with
# readelf --dyn-syms, is GLIBC_2.16, older than every supported suite.
get_xh_depends() {
    case "$1" in
        "armhf") echo "libc6 (>= 2.16), libgcc-s1 (>= 4.2)" ;;
        *)       echo "" ;;
    esac
}

# Function to build for a specific architecture
build_architecture() {
    local build_arch=$1
    local xh_release

    xh_release=$(get_xh_release "$build_arch")
    if [ -z "$xh_release" ]; then
        echo "❌ Unsupported architecture: $build_arch"
        echo "Supported architectures: amd64, arm64, armhf"
        return 1
    fi

    echo "Building for architecture: $build_arch using $xh_release"

    # Clean up any previous builds for this architecture
    rm -rf "$xh_release" || true
    rm -f "${xh_release}.tar.gz" || true

    # Download and extract upstream's release tarball for this architecture
    if ! wget "https://github.com/ducaale/xh/releases/download/v${xh_VERSION}/${xh_release}.tar.gz"; then
        echo "❌ Failed to download xh for $build_arch"
        return 1
    fi

    if ! tar -xzf "${xh_release}.tar.gz"; then
        echo "❌ Failed to extract xh for $build_arch"
        return 1
    fi

    rm -f "${xh_release}.tar.gz"

    for f in xh doc/xh.1 doc/CHANGELOG.md completions/xh.bash completions/_xh completions/xh.fish; do
        if [ ! -f "$xh_release/$f" ]; then
            echo "❌ Unexpected tarball layout: $xh_release/$f not found"
            return 1
        fi
    done

    # One package for every suite: upstream ships one binary per architecture.
    FULL_VERSION="$xh_VERSION-${BUILD_VERSION}~gaofn_${build_arch}"
    echo "  Building $FULL_VERSION"

    if ! docker build . -t "xh-$build_arch" \
        --build-arg xh_VERSION="$xh_VERSION" \
        --build-arg BUILD_VERSION="$BUILD_VERSION" \
        --build-arg FULL_VERSION="$FULL_VERSION" \
        --build-arg ARCH="$build_arch" \
        --build-arg XH_RELEASE="$xh_release" \
        --build-arg XH_DEPENDS="$(get_xh_depends "$build_arch")"; then
        echo "❌ Failed to build Docker image for $build_arch"
        return 1
    fi

    id="$(docker create "xh-$build_arch")"
    if ! docker cp "$id:/xh_$FULL_VERSION.deb" - > "./xh_$FULL_VERSION.deb"; then
        echo "❌ Failed to extract .deb package for $build_arch"
        return 1
    fi
    docker rm "$id" >/dev/null || true

    if ! tar -xf "./xh_$FULL_VERSION.deb"; then
        echo "❌ Failed to extract .deb contents for $build_arch"
        return 1
    fi

    # Clean up extracted directory
    rm -rf "$xh_release" || true

    echo "✅ Successfully built for $build_arch"
    return 0
}

# Main build logic
if [ "$ARCH" = "all" ]; then
    echo "🚀 Building xh $xh_VERSION-$BUILD_VERSION for all supported architectures..."
    echo ""

    # All supported architectures (the ones upstream publishes a Linux build for)
    ARCHITECTURES=("amd64" "arm64" "armhf")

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
    ls -la xh_*.deb
else
    # Build for single architecture
    if ! build_architecture "$ARCH"; then
        exit 1
    fi
fi
