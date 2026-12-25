# Stage 1 - Build
FROM swift:6.4 AS build

WORKDIR /build

# Copy manifests and source structure for dependency resolution
# (Package.swift enumerates CSS files from Sources/ at manifest parse time)
COPY Package.swift Package.resolved ./
COPY Sources/ Sources/
COPY Tests/ Tests/
RUN swift package resolve

# Build release binary
RUN swift build -c release

# Compile CSS: concatenate all .css files from Views directory into Public/css/styles.css
RUN mkdir -p Public/css && \
    find Sources/mechasqueak/WebServer/Views/ -name '*.css' | sort | xargs cat > Public/css/styles.css

# Stage 2 - Runtime
FROM swift:6.4-slim

# Ubuntu security updates on top of the Swift release, which can lag the archive. The slim
# image ships Canonical's pebble service manager, which mechasqueak never runs; its Go
# runtime lags the Go security releases, so it is removed.
RUN apt-get update && \
    apt-get upgrade -y --no-install-recommends && \
    rm -rf /var/lib/apt/lists/* /usr/bin/pebble

WORKDIR /app

# Copy release binary from build stage
COPY --from=build /build/.build/release/mechasqueak ./mechasqueak

# Copy runtime assets
COPY localisation/ localisation/
COPY templates/ templates/
COPY regions.json .
COPY namedbodies.json .
COPY unobtainable-permits.json .
COPY Public/ Public/
COPY --from=build /build/Public/css/ Public/css/

# Bake version info into image
ARG BUILD_VERSION=unknown
RUN echo "${BUILD_VERSION}" > /app/version.txt

# Create data directory for token persistence
RUN mkdir -p /data

EXPOSE 8080

CMD ["./mechasqueak"]
