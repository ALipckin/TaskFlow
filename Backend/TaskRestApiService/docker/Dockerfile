FROM golang:1.24-alpine

RUN apk add --no-cache libc6-compat bash git

WORKDIR /app

# Copy go mod files first for better caching
COPY go.mod go.sum ./
RUN go mod download

# Copy source code
COPY . .

# Generate swagger docs
RUN go install github.com/swaggo/swag/cmd/swag@latest
RUN swag init

# Build the application
RUN go build -o task-rest-api-service main.go

CMD ["./task-rest-api-service"]