# Development Environment Setup

## Run the setup script

```shell
./devenv.sh
```

and wait for all the components to be installed.

The script is performing the following actions

- starting minikube
- configuring the dev namespace
- log in to Docker Hub (only if `DOCKER_USERNAME` and `DOCKER_PASSWORD` are set)
- adding all required helm repos
- configuring the local DB
- installing services
- setting up port-forwards for service access

## Port Forwards

The setup script automatically sets up port-forwards so that the required applications & services can be accessed from the host machine.

```shell
_____________________________________________________________________________________________
| SERVICE                        | PORT | URL                                                |
---------------------------------------------------------------------------------------------
| svc/user-service               | 8080 | http://127.0.0.1:8080                              |
| svc/db-devenv-postgresql       | 5432 |                                                    |
---------------------------------------------------------------------------------------------
```

The port forward script can also be run manually...

```shell
./scripts/port-forwards.sh
```

there is an accompanying port forward kill script if required...

```shell
./scripts/kill-port-forwards.sh
```

## Accessing Cluster Services


### UI Access

**Home page:** [http://127.0.0.1:8080](http://127.0.0.1:8080)  
**API      :** [http://127.0.0.1:8080/swagger-ui/index.html](http://127.0.0.1:8080/swagger-ui/index.html)

### DB Access

![DBeaver connection settings for the devenvdb database on localhost port 5432](/assets/images/postgres.png)


