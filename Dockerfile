# Use the official Jenkins LTS image with JDK 21 as the base image
FROM jenkins/jenkins:2.541.3-jdk21

# Switch to root user to be able to install system packages
USER root

# Install Docker CLI so Jenkins can trigger Docker builds
RUN apt-get update && apt-get install -y lsb-release ca-certificates curl && \
    # Create the directory for third-party apt keyrings (Docker's GPG key goes here)
    install -m 0755 -d /etc/apt/keyrings && \
    # Download Docker's official GPG signing key and save it to the keyring directory
    curl -fsSL https://download.docker.com/linux/debian/gpg -o /etc/apt/keyrings/docker.asc && \
    # Make the GPG key readable by all users (required by apt)
    chmod a+r /etc/apt/keyrings/docker.asc && \
    # Add the official Docker apt repository for the current Debian version
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] \
    https://download.docker.com/linux/debian $(. /etc/os-release && echo \"$VERSION_CODENAME\") stable" \
    # Write the repository definition into apt's sources list
    | tee /etc/apt/sources.list.d/docker.list > /dev/null && \
    # Update package list again (now includes Docker repo) and install the Docker CLI and rsync
    # docker-ce-cli: the Docker command-line tool (not the daemon — the daemon runs in the dind sidecar)
    # rsync: used in Jenkinsfiles to efficiently sync files to the remote deployment server
    apt-get update && apt-get install -y docker-ce-cli rsync && \
    # Clean up apt cache and package lists to reduce the final image size
    apt-get clean && rm -rf /var/lib/apt/lists/*

# Drop back to the unprivileged jenkins user for all subsequent commands
USER jenkins

# Pre-install Jenkins plugins baked into the image so they are available on first startup:
# blueocean: modern pipeline UI
# docker-workflow: allows using Docker containers as build agents in Jenkinsfiles
# json-path-api: dependency required by several other plugins for JSON parsing
RUN jenkins-plugin-cli --plugins "blueocean docker-workflow json-path-api"
