# Kubernetes Development Environment (k8s-devenv)

A new developer gets a cluster, a database, a service and a debugger with one command.

`./devenv.sh` does the following:

1. Starts minikube if it is not already running (4 CPUs and 8 GB of memory on Linux and WSL, the maximum available on macOS).
2. Stops unless the current `kubectl` context is `minikube`.
3. Creates the `devenv` namespace.
4. Logs in to Docker Hub, only if `DOCKER_USERNAME` and `DOCKER_PASSWORD` are set.
5. Adds the Bitnami Helm repository.
6. Installs or upgrades PostgreSQL, with a `devenvdb` database and a `devenv` user for local use.
7. Installs or upgrades `user-service` from its Helm chart.
8. Forwards ports 8080 (`user-service`) and 5432 (PostgreSQL) to your machine.

```mermaid
flowchart LR
    subgraph host["Developer machine"]
        script["devenv.sh"]
        skaffold["Skaffold<br>run, dev, debug"]
        clients["Browser, DB client,<br>JVM debugger"]
    end
    subgraph cluster["minikube, namespace devenv"]
        service["user-service"]
        db[("PostgreSQL")]
    end
    script -->|Helm install| service
    script -->|Helm install| db
    skaffold -->|build and deploy| service
    clients -->|"port-forward 8080"| service
    clients -->|"port-forward 5005 (debug)"| service
    clients -->|"port-forward 5432"| db
    service --> db
```

<a href="https://camelcase.club/media-hub/videos/k8s_devenv_mini.mp4">
    <img src="assets/images/devenv.png" alt="Zellij terminal showing the project folder, a k9s list of running pods and the deployed Helm releases, with a play button" width="600"/>
</a>

**Click the image for a [demo video](https://camelcase.club/media-hub/videos/k8s_devenv_mini.mp4).** It was recorded in November 2024.

## Status

Last verified in December 2024. A fresh run is not expected to work today. There are two known blockers:

- The `user-service` Helm chart on GHCR cannot be pulled anonymously. It needs authentication.
- The pinned PostgreSQL chart (16.0.3) points at an image tag that has moved on Docker Hub.

There may be others, because nothing has been run since.

## Prerequisites

This environment depends on the following tools, which are essential for running Kubernetes locally and managing your environment:

- Unix OS
- [Minikube](https://minikube.sigs.k8s.io/)
- [kubectl](https://kubernetes.io/docs/tasks/tools/#kubectl)
- [Helm](https://helm.sh/)
- [Skaffold](https://skaffold.dev/)

For detailed setup instructions, refer to [prerequisites.md](docs/prerequisites.md)


## Devenv Environment Setup

To set up the development environment, run:

```shell
./devenv.sh
```

The deployed service, `user-service`, is a Spring Boot application built with Gradle.

For more information on the setup script, see [setup-devenv.md](docs/setup-devenv.md)

## Useful complementary tools

These tools are not required but can enhance your development experience:

- [zellij](https://zellij.dev/) - Terminal multiplexer for managing multiple terminal windows.
- [k9s](https://k9scli.io/) - A terminal-based UI to interact with Kubernetes clusters.
- [kubectx](https://github.com/ahmetb/kubectx) - A tool to switch between Kubernetes contexts easily.
- [kubens](https://github.com/ahmetb/kubectx) - A tool to switch between Kubernetes namespaces.

For more information on setting up these tools, refer to [optional-tooling.md](docs/optional-tooling.md)

## How to use this development environment

### Kubernetes Dashboard

![Kubernetes Dashboard showing healthy workloads in the devenv namespace](assets/images/k8s-dashboard.png)

Run the following command to access the Kubernetes Dashboard:

```shell
minikube dashboard
```

Then, navigate to the provided URL.

### Deploying code

The environment uses **Skaffold** as a tool to package and deploy source code directly into the local k8s cluster. Each project contains a `skaffold.yaml` definition file that tells Skaffold how to handle local deployments (see example `skaffold.yaml` [here](https://github.com/mm-camelcase/user-service/blob/main/skaffold.yaml))

#### Deploying Pod Resources

Resource deployments use Helm-style Skaffold configs (i.e. Skaffold generates Helm install and update commands).

To deploy source code (assuming code is built first using `./gradlew clean build`) into the local cluster, run the following command from the same location as the `skaffold.yaml` definition file:

```shell
skaffold run --port-forward
```

or Skaffold can monitor your source code for changes using...

```shell
skaffold dev --port-forward
```


### Debugging code

To deploy a service in debug mode, run:

```shell
skaffold debug
```

The deploy will automatically set up a port forward for debugging on port `5005`. Configure your debugger as a remote JVM debugger (e.g. in IntelliJ):

![IntelliJ remote JVM debug configuration for localhost port 5005](assets/images/debugger.jpg)

### Update the cluster

To update services to the latest available versions, run the setup script again. It upgrades the Helm releases in place. The database step is not fully idempotent: the password and the persistent volume may need attention (see [configure-db.sh](scripts/configure-db.sh)).

### Delete the cluster

To remove all traces of your cluster and start over, you can run:

```shell
minikube delete
```

