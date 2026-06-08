# weft-loom-cpp — C/C++ compile sandbox image for weft-loom.
#
# Consumed by weft-agent when a weft-loom compile job has
# language="cpp" or language="c". Ships gcc + clang + cmake + make +
# ninja + pkg-config. Both toolchains so the job can pick (`make`
# uses gcc by default ; CMake projects can switch via -DCMAKE_CXX_
# COMPILER=clang++).
#
# Invocation contract :
#
#   docker run --rm \
#     -v <project>:/workspace:ro \
#     -v <scratch>:/workspace/.build:rw \
#     ghcr.io/openweft/weft-loom-cpp \
#     /bin/sh -c "cmake -S /workspace -B /workspace/.build -G Ninja && \
#                 cmake --build /workspace/.build"

FROM debian:13-slim

RUN apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
        build-essential \
        clang \
        cmake \
        make \
        ninja-build \
        pkg-config \
        git \
        ca-certificates \
 && apt-get clean \
 && rm -rf /var/lib/apt/lists/*

RUN useradd --create-home --shell /bin/bash --uid 1000 build \
 && mkdir -p /workspace \
 && chown build:build /workspace

USER build
WORKDIR /workspace

# Default : CMake + Ninja against the project root, output to
# /workspace/.build/. Override via job ExtraArgs for Make-based or
# unusual layouts.
CMD ["/bin/sh", "-c", "cmake -S /workspace -B /workspace/.build -G Ninja && cmake --build /workspace/.build"]

LABEL org.opencontainers.image.title="weft-loom-cpp"
LABEL org.opencontainers.image.description="C/C++ compile sandbox for weft-loom (gcc + clang + cmake + make + ninja)"
LABEL org.opencontainers.image.source="https://github.com/openweft/weft-loom-cpp"
LABEL org.opencontainers.image.licenses="BSD-3-Clause"
