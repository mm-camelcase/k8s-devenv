<h1 align="center">Kubernetes Development Environment (k8s-devenv)</h1>

<p align="center">
  <strong>A local Kubernetes development environment on minikube.</strong><br>
  Shell scripts that set it up with one command. <code>./devenv.sh</code> starts the cluster, installs PostgreSQL and one service with Helm, and forwards their ports to your machine.
</p>

<p align="center">
  <img alt="Kubernetes" src="https://img.shields.io/badge/Kubernetes-326CE5?logo=kubernetes&logoColor=white">
  <img alt="Helm" src="https://img.shields.io/badge/Helm-0F1689?logo=helm&logoColor=white">
  <img alt="Skaffold" src="https://img.shields.io/badge/Skaffold-2AA2D6?logo=skaffold&logoColor=white">
</p>

<p align="center">
  <a href="#run-it">Run it</a> ·
  <a href="#how-it-works">How it works</a> ·
  <a href="#use-the-environment">Use the environment</a> ·
  <a href="#limits">Limits</a> ·
  <a href="AGENTS.md">For agents</a>
</p>

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/readme/overview-dark.svg">
    <img src="docs/readme/overview-light.svg" width="560" alt="Diagram: On the developer machine, devenv.sh installs PostgreSQL and user-service with Helm, and Skaffold builds and deploys code with run, dev or debug. Both act on minikube, in the namespace devenv, where user-service, a Spring Boot service, uses PostgreSQL with the database devenvdb. Port-forwards bring three ports back to the developer machine: 8080 for a browser, 5005 for a JVM debugger and 5432 for a database client.">
  </picture>
</p>

**Status:** last verified in December 2024. A fresh run is not expected to work today: the `user-service` Helm chart cannot be pulled without authentication, and the pinned PostgreSQL chart points at an image tag that has moved. See [Limits](#limits).

**Stack:** Bash, Kubernetes on minikube, kubectl, Helm, Skaffold, PostgreSQL.

## What it shows

- **One entry point.** [`devenv.sh`](devenv.sh) calls the scripts in [`scripts/`](scripts/) in order: cluster, namespace, Helm repository, database, service, port-forwards.
- **A guard against the wrong cluster.** [`check-context.sh`](scripts/check-context.sh) stops the run unless the current `kubectl` context is `minikube`.
- **Settings kept apart from steps.** The Helm values and the namespace live in [`resources/`](resources/). [`db-values.yaml`](resources/db-values.yaml) creates the `devenvdb` database and the `devenv` user.

## Run it

You need a Unix OS, [Minikube](https://minikube.sigs.k8s.io/), [kubectl](https://kubernetes.io/docs/tasks/tools/#kubectl), [Helm](https://helm.sh/) and [Skaffold](https://skaffold.dev/). The install steps are in [prerequisites.md](docs/prerequisites.md).

```shell
./devenv.sh
```

A run from November 2024:

<a href="https://camelcase.club/media-hub/videos/k8s_devenv_mini.mp4">
    <img src="assets/images/devenv.png" alt="Zellij terminal showing the project folder, a k9s list of running pods and the deployed Helm releases, with a play button" width="600"/>
</a>

**Click the image for a [demo video](https://camelcase.club/media-hub/videos/k8s_devenv_mini.mp4).** It was recorded in November 2024.

These tools are not required but help: [zellij](https://zellij.dev/) (a terminal multiplexer), [k9s](https://k9scli.io/) (a terminal UI for Kubernetes clusters), and [kubectx and kubens](https://github.com/ahmetb/kubectx) (switch between contexts and namespaces). See [optional-tooling.md](docs/optional-tooling.md).

## How it works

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

The deployed service, `user-service`, is a Spring Boot application built with Gradle. For more on the setup script, see [setup-devenv.md](docs/setup-devenv.md).

## Use the environment

### Kubernetes Dashboard

![Kubernetes Dashboard showing healthy workloads in the devenv namespace](assets/images/k8s-dashboard.png)

Run this, then open the URL it gives:

```shell
minikube dashboard
```

### Deploy code

Skaffold packages source code and deploys it into the local cluster. Each project has a `skaffold.yaml` file that tells Skaffold how to deploy it. See the [`skaffold.yaml` of user-service](https://github.com/mm-camelcase/user-service/blob/main/skaffold.yaml). The configs are Helm-style: Skaffold generates the Helm install and update commands.

Build the code first with `./gradlew clean build`. Then run this from the folder that holds `skaffold.yaml`:

```shell
skaffold run --port-forward
```

Or let Skaffold monitor your source code for changes:

```shell
skaffold dev --port-forward
```

### Debug code

To deploy a service in debug mode, run:

```shell
skaffold debug
```

The deploy sets up a port-forward for debugging on port `5005`. Configure your debugger as a remote JVM debugger, for example in IntelliJ:

![IntelliJ remote JVM debug configuration for localhost port 5005](assets/images/debugger.jpg)

### Update the cluster

To update services to the latest available versions, run the setup script again. It upgrades the Helm releases in place. The database step is not fully idempotent, see [Limits](#limits).

### Delete the cluster

To remove all traces of your cluster and start over, run:

```shell
minikube delete
```

## Limits

- **A fresh run is not expected to work today.** It was last verified in December 2024. There are two known blockers:
  - The `user-service` Helm chart on GHCR cannot be pulled anonymously. It needs authentication.
  - The pinned PostgreSQL chart (16.0.3) points at an image tag that has moved on Docker Hub.

  There may be others, because nothing has been run since.
- **The database step is not fully idempotent.** The password and the persistent volume may need attention. See [configure-db.sh](scripts/configure-db.sh).
- **The setup stops other port-forwards.** `devenv.sh` runs [kill-port-forwards.sh](scripts/kill-port-forwards.sh), which stops only the `kubectl port-forward` processes this repo started. It also runs [kill-sk-port-forwards.sh](scripts/kill-sk-port-forwards.sh), which stops every Skaffold process on the machine that uses `--port-forward`.
- **Local use only.** The database user and its password are throwaway values for minikube.
- **No tests.** The check reads every script for syntax errors and starts nothing.

## Work on it

```shell
for f in devenv.sh scripts/*.sh; do bash -n "$f" || exit 1; done
```

The check reads every script for syntax errors and starts nothing. There are no tests.

Coding agents: read [`AGENTS.md`](AGENTS.md) first. It has the check command and the rules for scripts that change the machine they run on.

## Related

- [user-service](https://github.com/mm-camelcase/user-service): the Spring Boot service this environment deploys.
- [layout.md](resources/zellij/layout.md): the zellij layout used in the demo.

## Licence

[MIT](LICENSE)
