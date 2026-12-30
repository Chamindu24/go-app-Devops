
# Stage 1: Build stage
# Use the official Go image with Go 1.22.5 to compile the application
FROM golang:1.22.5 AS base

# Set /app as the working directory inside the container
WORKDIR /app

# Copy the Go module file to download project dependencies
COPY go.mod .

# Download the Go dependencies
RUN go mod download

# Copy the remaining application source code into the container
COPY . .

# Compile the Go application and generate an executable named main
RUN go build -o main .


# Stage 2: Final runtime stage
# Use a minimal Distroless image instead of a full OS image
# This reduces the image size and unnecessary attack surface
FROM gcr.io/distroless/base

# Copy the compiled executable from the build stage
COPY --from=base /app/main .

# Copy the static assets required by the application
COPY --from=base /app/static /static

# Document that the application listens on port 8080
EXPOSE 8080

# Start the application when the container launches
# Exec form runs the application directly without a shell
CMD ["./main"]
