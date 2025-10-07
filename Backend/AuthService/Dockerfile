FROM golang:1.24.0-alpine

ENV CGO_ENABLED=1

RUN apk add --no-cache \
    bash \
    git \
    gcc \
    musl-dev \
    libc6-compat \
    sqlite-dev

WORKDIR /app

# Copy go mod files first for better caching
COPY go.mod go.sum ./
RUN go mod download

# Copy source code
COPY . .

# Build the application
RUN go build -o auth-service main.go

CMD ["./auth-service"]
