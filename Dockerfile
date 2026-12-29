FROM --platform=$BUILDPLATFORM golang:1.27.5-alpine AS build

WORKDIR /src
COPY go.mod go.sum ./
RUN go mod download
COPY . .
ARG TARGETOS TARGETARCH VERSION=dev COMMIT=unknown
RUN CGO_ENABLED=0 GOOS=$TARGETOS GOARCH=$TARGETARCH go build -trimpath \
    -ldflags "-s -w -X github.com/prometheus/common/version.Version=$VERSION -X github.com/prometheus/common/version.Revision=$COMMIT" \
    -o /uwsgi_exporter ./cmd/uwsgi_exporter

# CA certificates only: no shell, no package manager
FROM gcr.io/distroless/static-debian13:nonroot

COPY --from=build /uwsgi_exporter /bin/uwsgi_exporter

# Same user as upstream (nobody)
USER 65534

EXPOSE 9117

ENTRYPOINT ["/bin/uwsgi_exporter"]
