FROM debian:12-slim AS builder

ARG VERSION=2.4
ENV GL_HOST=gitlab.com
ENV GL_REPO=kart-krew-dev/ring-racers.git

RUN apt-get update && apt-get install -y --no-install-recommends \
    git ca-certificates gcc g++ cmake build-essential ninja-build \
    libcurl4-openssl-dev zlib1g-dev libpng-dev libogg-dev \
    libvorbis-dev libvpx-dev libyuv-dev libsdl2-dev libopus-dev \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /ringracers-source
RUN git clone --depth 1 --branch v${VERSION} "https://${GL_HOST}/${GL_REPO}" . \
    && cmake --preset ninja-release \
    && cmake --build --preset ninja-release -- -j 2

FROM debian:12-slim

ARG VERSION=2.4
ENV GH_HOST=github.com
ENV GH_PATH=KartKrewDev/RingRacers/releases/download

RUN apt-get update && apt-get install -y --no-install-recommends \
    wget unzip ca-certificates \
    libcurl4 zlib1g libpng16-16 libogg0 \
    libvorbis0a libvorbisfile3 libvpx7 libyuv0 libsdl2-2.0-0 libopus0 \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /ringracers

RUN wget -q "https://${GH_HOST}/${GH_PATH}/v${VERSION}/Dr.Robotnik.s-Ring-Racers-v${VERSION}-Assets.zip" \
    && unzip -q "Dr.Robotnik.s-Ring-Racers-v${VERSION}-Assets.zip" \
    && rm "Dr.Robotnik.s-Ring-Racers-v${VERSION}-Assets.zip"

COPY --from=builder /ringracers-source/build/ninja-release/bin/ringracers_v${VERSION} /ringracers/ringracers
RUN chmod +x /ringracers/ringracers

RUN useradd -m -d /home/container container
ENV USER=container HOME=/home/container RINGRACERSWADDIR=/ringracers
WORKDIR /home/container

CMD ["/bin/bash"]

COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

ENTRYPOINT ["/bin/bash", "/entrypoint.sh"]