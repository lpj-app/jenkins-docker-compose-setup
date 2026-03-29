# Jenkins Docker Compose Setup

This setup is meant to host Jenkins itself as a Docker container (built as a docker-compose file for better handling - based on [Jenkins' official setup instructions](https://www.jenkins.io/doc/book/installing/docker/)). Since Jenkins needs to build Docker images (e.g. [website containers](https://www.blog.lpj.app/docker/deploy-nextjs-websites-with-docker)) as part of its pipelines, it needs access to a Docker daemon. Instead of mounting the host's Docker socket and give Jenkins full root-level access to the host, a separate Docker-in-Docker instance runs its own isolated daemon. So Jenkins talks to it's own Docker instance over TLS and can build and run containers without getting more permissions than it needs.

## What's inside

- **jenkins-docker** — a Docker-in-Docker (DinD) instance that acts as the Docker daemon
- **jenkins-blueocean** — Jenkins LTS with the Blue Ocean UI, Docker CLI, and `rsync` integrated via the seperate Dockerfile

Jenkins talks to the DinD container over TLS, so the host Docker socket is never exposed.

## Prerequisites

- Docker + Docker Compose installed on the host

## Start

```bash
docker compose up -d --build
```

Jenkins will be available at `http://localhost:8082`.

## Unlock Jenkins

On first start, Jenkins generates an initial admin password. Retrieve it with:

```bash
docker exec jenkins-blueocean cat /var/jenkins_home/secrets/initialAdminPassword
```

Paste it into the Jenkins web interface, create a user and install the suggested plugins.

## Stop

```bash
docker compose down
```

Data is persisted in the `jenkins-data` Docker volume, so it survives restarts.

---
## License

See [LICENSE](./LICENSE).

--- 

&copy; [lpj.app](https://github.com/lpj-app). Licensed under MIT.
