FROM golang:1.24.0-alpine

RUN apk add --no-cache libc6-compat bash git

WORKDIR /app

# Copy go mod files first for better caching
COPY go.mod go.sum ./
RUN go mod download

# Copy source code
COPY . .

# Build the application
RUN go build -o notify-service main.go

CMD ["./notify-service"]
