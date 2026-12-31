# Build in backend/aaron_hospital_server with docker build .
# Mount config/passwords.yaml at runtime.

# Build stage
FROM dart:3.14.2 AS build

WORKDIR /app/aaron_hospital_server
COPY pubspec.yaml pubspec.lock ./
RUN dart pub get --enforce-lockfile
COPY . .

# Compile the server executable.
WORKDIR /app/aaron_hospital_server
RUN dart compile exe bin/main.dart -o bin/server

# Add a fallback for the copy of possibly missing directories.
RUN mkdir -p config web migrations

# Final stage
FROM alpine:latest
WORKDIR /app

# Environment variables
ENV runmode=production
ENV serverid=default
ENV logging=normal
ENV role=monolith

# Copy runtime dependencies
COPY --from=build /runtime/ /

# Copy compiled server executable
COPY --from=build /app/aaron_hospital_server/bin/server server

# Copy configuration files and resources
COPY --from=build /app/aaron_hospital_server/config/ config/
COPY --from=build /app/aaron_hospital_server/web/ web/
COPY --from=build /app/aaron_hospital_server/migrations/ migrations/

# This file is required to enable the endpoint log filter in Insights.
COPY --from=build /app/aaron_hospital_server/lib/src/generated/protocol.yaml lib/src/generated/protocol.yaml

# Expose ports
EXPOSE 8080
EXPOSE 8081
EXPOSE 8082

# Define the entrypoint command
ENTRYPOINT ./server --mode=$runmode --server-id=$serverid --logging=$logging --role=$role
