# Build environment for the Operating-Systems repository.
#
# Build the image (from the repo root):
#   docker build -f ci/containers/Dockerfile -t os-projects-build .
#
# Build the repository inside it:
#   docker run --rm -v "$PWD":/workspace os-projects-build bash -c 'cmake -S . -B build && cmake --build build'

FROM rockylinux:10.3.20261112-minimal@sha256:ebbe4974967270dceb6914ded7ae062d750faacf0d82ba10455c65376e00af9a

ARG SFML_VERSION=3.0.2
ARG UNITY_VERSION=v2.7.0

# Toolchain and libraries used by the components that are part of the top-level build:
#   - gcc/gcc-c++/make/cmake : C and C++ builds (SFML 3 needs CMake >= 3.28 and C++17)
#   - git-core/ca-certificates: fetching SFML and Unity sources
#   - openssl-devel          : security/kernel_keypair_talk (libcrypto)
#   - gmp-devel              : linux_operations/fibanocci_kernel_driver (test-with-gmp)
#   - zlib-devel             : linux_operations/modified_ps includes <zconf.h>
RUN microdnf -y install --enablerepo=crb --setopt=install_weak_deps=0 --nodocs \
        ca-certificates \
        cmake \
        gcc \
        gcc-c++ \
        git-core \
        gmp-devel \
        make \
        openssl-devel \
        zlib-devel \
    && microdnf clean all \
    && rm -rf /var/cache/dnf /var/cache/yum

# Unity (unit test framework used by modified_cp).
# The repo's CMake looks for unity.h in /usr/local/include/unity and libunity.a in /usr/local/lib.
RUN git clone --quiet --depth 1 --branch "${UNITY_VERSION}" \
        https://github.com/ThrowTheSwitch/Unity.git /tmp/unity \
    && cmake -S /tmp/unity -B /tmp/unity/build \
        -DCMAKE_BUILD_TYPE=Release \
        -DCMAKE_INSTALL_LIBDIR=lib \
    && cmake --build /tmp/unity/build --parallel "$(nproc)" \
    && cmake --install /tmp/unity/build \
    && rm -rf /tmp/unity

# SFML 3 (static). networking/port_scanner sets SFML_STATIC_LIBRARIES and only uses the
# Network and System modules, so Window/Graphics/Audio (and their X11/OpenGL/OpenAL
# dependencies) are not built.
RUN git clone --quiet --depth 1 --branch "${SFML_VERSION}" \
        https://github.com/SFML/SFML.git /tmp/sfml \
    && cmake -S /tmp/sfml -B /tmp/sfml/build \
        -DCMAKE_BUILD_TYPE=Release \
        -DCMAKE_INSTALL_LIBDIR=lib \
        -DBUILD_SHARED_LIBS=OFF \
        -DSFML_BUILD_WINDOW=OFF \
        -DSFML_BUILD_GRAPHICS=OFF \
        -DSFML_BUILD_AUDIO=OFF \
        -DSFML_BUILD_NETWORK=ON \
        -DSFML_BUILD_EXAMPLES=OFF \
        -DSFML_BUILD_DOC=OFF \
        -DSFML_BUILD_TEST_SUITE=OFF \
    && cmake --build /tmp/sfml/build --parallel "$(nproc)" \
    && cmake --install /tmp/sfml/build \
    && rm -rf /tmp/sfml

WORKDIR /workspace

CMD ["bash"]
