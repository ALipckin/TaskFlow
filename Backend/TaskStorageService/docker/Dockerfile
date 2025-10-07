FROM golang:1.22.2-alpine

RUN apk add --no-cache \
    libc6-compat \
    bash \
    git \
    build-base \
    protobuf-dev

RUN go install google.golang.org/protobuf/cmd/protoc-gen-go@v1.28 && \
    go install google.golang.org/grpc/cmd/protoc-gen-go-grpc@v1.3

WORKDIR /app

# Copy go mod files first for better caching
COPY go.mod go.sum ./
RUN go mod download

# Copy source code
COPY . .

# Generate protobuf files using system protoc
RUN protoc --go_out=. --go_opt=paths=source_relative \
    --go-grpc_out=. --go-grpc_opt=paths=source_relative \
    proto/task.proto

# Build the application
RUN go build -o task-storage-service main.go

CMD ["./task-storage-service"]