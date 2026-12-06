# syntax=docker/dockerfile:1
# Base images are pinned by digest; Dependabot keeps them current.
FROM golang:1.27.4-alpine@sha256:70bd7ddea8b6cbe5d6943cde279d6b67feb10cc924fb9100d1d8757c1575b280 AS build
WORKDIR /src
COPY go.mod go.sum ./
RUN go mod download
COPY . .
ARG VERSION=dev
RUN CGO_ENABLED=0 go build -trimpath -ldflags "-s -w -X main.version=${VERSION}" -o /garmin-mcp ./cmd/garmin-mcp

FROM gcr.io/distroless/static-debian13:nonroot@sha256:8ce6dd87e9823c5b48dcfb2c8604714ccb351ce59607327bcc4957448da279b5
# Proves ownership of the image to the official MCP Registry.
LABEL io.modelcontextprotocol.server.name="io.github.sasha-sup/garmin-mcp"
LABEL org.opencontainers.image.source="https://github.com/sasha-sup/garmin-mcp" \
      org.opencontainers.image.description="Unofficial read-only MCP server for your own Garmin Connect data" \
      org.opencontainers.image.licenses="MIT"
COPY --from=build /garmin-mcp /garmin-mcp
# The container is started per session (docker run -i --rm), so the cache only
# lives for that session; mount a volume here to keep it.
ENV GARMIN_CACHE_DIR=/tmp/garmin-mcp
ENTRYPOINT ["/garmin-mcp"]
