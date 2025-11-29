# COSMOS Enterprise Edition Security Considerations Running with Docker Compose

> [!IMPORTANT]
> Statement of Confidentiality & Non-Disclosure
>
> This document contains proprietary and confidential information. All data submitted to customer is provided in reliance upon its consent not to use or disclose any information contained herein except in the context of its business dealings with OpenC3, Inc. The recipient of this document agrees to inform its present and future employees and partners who view or have access to the document's content of its confidential nature.
>
> The recipient agrees to instruct each employee that they must not disclose any information concerning this document to others except to the extent that such matters are generally known to, and are available for use by, the public. The recipient also agrees not to duplicate or distribute or permit others to duplicate or distribute any material contained herein without OpenC3, Inc.'s express written consent.
>
> OpenC3, Inc. retains all title, ownership and intellectual property rights to the material and trademarks contained herein, including all supporting documentation, files, marketing material, and multimedia.
>
> BY ACCEPTANCE OF THIS DOCUMENT, THE RECIPIENT AGREES TO BE BOUND BY THE AFOREMENTIONED STATEMENT.

# Overview

This document discusses how to properly secure COSMOS Enterprise Edition when running on a single server using Docker Compose. It aims to discuss the technical limitations of containerized technology and give appropriate recommendations to provide the best possible security at each layer of the protocol stack.

## Runtime Secrets in Docker

There are two ways to pass runtime secrets into containers. The first method is using environment variables, and the second is mounting files into the container. Each has its own limitations.

Environment variables passed to containers can be sourced either from host environment variables or from a .env file. Files mounted into containers must exist as local files accessible by the user starting COSMOS.

In both cases, the secrets need to be available to the user account starting COSMOS. This account needs to be able to start containers, so it must already have sufficient trust to control container lifecycles, and all data within the containers.

Most standard containers for databases like Postgres and Minio are setup to receive secrets through environment variables, and do not support the mounted file method.

For a thorough discussion of secrets in Docker, see the official thread here: https://github.com/moby/moby/issues/13490

## Note Regarding Kubernetes

There are somewhat more secure methods available to Kubernetes which has a built-in secrets storage mechanism. This mechanism can provide an alternative mechanism to eliminate the need for local files containing secrets. However, it is more difficult to setup, and the secrets still end up as either environment variables or files set for the Kubernetes pods.

# Security Boundaries

Proper security is always a matter of trade-offs and layers. The most secure possible computer is turned off, but it is also not very useful.

This section discusses the different security boundaries relevant to COSMOS and a recommended method of protecting each layer sufficiently.

## Recommended Configuration

COSMOS is a web application, and it is most efficiently used if the user-frontend portions of the application are offloaded from the COSMOS server to client machines running web browsers with their own set of resources. This diagram shows the recommended configuration and each layer is discussed in detail in later sections.

Note that this configuration requires intentionally changing the default Traefik service port configuration in compose.yaml to open Traefik to the network and to give it SSL certificates.

![Public Config](images/public_config.png)

## Local Only Configuration

By default, the compose.yaml file only configures Traefik to listen to localhost (127.0.0.1). If no outside access is needed, this configuration keeps COSMOS completely off the network and is therefore only vulnerable to local users of the host computer. In this configuration, configuring SSL certificates is also not necessary.

![Local Config](images/local_config.png)

## Docker Network

All of the COSMOS containers run in a Docker network called openc3-cosmos-network. Only the Traefik Load Balancer is exposed directly to any outside network, with one port for HTTP traffic and another for HTTPS traffic. If HTTPS is enabled, then all HTTP traffic is redirected to HTTPS.

The load balancer is configured to route specific paths to either Keycloak, Minio, or the COSMOS APIs, which also makes them available to the outside network through the same hostname as the load balancer.

Other COSMOS services such as Postgres, Redis, and all of the worker microservices within COSMOS have no direct exposure outside of the Docker Network.

## Host Computer

The host computer is the most critical layer to protect because it has control of the Docker infrastructure. A user with docker access on the host computer can:

1. Kill all containers
2. Access any container with root permission and view all files and data in the container
3. See the environment variables for any process
4. Read all of the COSMOS configuration files

The host computer should ideally be dedicated to running COSMOS and have limited access by only trusted users.

The Host Computer in its default configuration only serves requests from localhost. However, it is recommended to open COSMOS up to the host’s network and run clients from other machines. This removes browser and other application load from the host computer and leaves the server fully dedicated to data processing and responding to API requests. It also allows for better securing of the host computer.

## Private Network

The COSMOS Security model is primarily designed to protect against unauthorized users/computers on the private network surrounding the host computer. Users on the private network can access COSMOS through the exposed Traefik load balancer ports on the host computer. Running COSMOS with SSL configured is required by default when exposing COSMOS to any network beyond localhost.

Only the COSMOS APIs, Minio, and Keycloak are routed through the load balancer. Each of these endpoints has its own set of credentials to allow access as discussed later in this document.

## Next Level Network Or Public Network

Between the next level network or public internet and the private network containing the host computer, should be a firewall device that prevents unauthorized access. Obviously preventing all access from outside the private network is the most secure.

Exposing COSMOS to the public internet is not recommended. The system itself should be secure, but the primary weakness is that there is no built-in denial of service (DOS) protection within COSMOS and an adversary could overwhelm the system with requests that would be rejected as unauthenticated. Potentially adding something like fail2ban to protect against DOS attacks would be a good future enhancement.

# Credentials

Many of the internal services in COSMOS require credentials. This section discusses what each service needs and how they are passed to the containers.

## Redis and Redis-Ephemeral

Redis receives credentials and Access Control List information from a file called users.acl. This file is found at openc3-enterprise-redis/users.acl and looks like this:

```sh
user healthcheck on nopass -@all +cluster|info +ping
user openc3 on #022bd57403439b2a3ec0c081cdd35d40a199bbd4ee6fc0e5113edd4fe1c10071 allkeys allchannels -@all +@read +@write +@pubsub +@connection +@transaction +info
user scriptrunner on #e808c74e210256ee7cf3ec165271544167de776d526f7fa94243e5cdcc08b0c1 resetkeys resetchannels ~running-script* ~*script-locks ~*script-breakpoints ~*openc3_log_messages &_action_cable_internal &script-api:* -@all +@read +@write +@pubsub +@hash +@connection
user admin on #749f09bade8aca755660eeb17792da880218d4fbdc4e25fbec279d7fe9f65d70 +@admin
user default off
```

The file defines four different user accounts and disables the default unauthenticated Redis account, so that all access must be authenticated. Passwords are specified as SHA-256 hashed values to remove saving cleartext passwords on disk. Passwords can also be specified as cleartext if desired by using the > character instead of # like “>password”. For example, “>openc3password” translates to “#022bd57403439b2a3ec0c081cdd35d40a199bbd4ee6fc0e5113edd4fe1c10071” as a SHA-256 hash. This hash was calculated using the openc3 util script with “./openc3.sh util hash openc3password”.

This file is mounted as a volume into both the openc3-redis and openc3-redis-ephemeral services in compose.yaml to configure Redis.

The username/password specified for the Redis openc3 and scriptrunner users must be known by the other COSMOS services so that they can access Redis. These are made available through the following lines in the .env file to the 5 COSMOS specific containers (openc3-cosmos-cmd-tlm-api, openc3-cosmos-script-runner-api, openc3-operator, openc3-metrics, and openc3-cosmos-init):

```sh
OPENC3_REDIS_USERNAME=openc3
OPENC3_REDIS_PASSWORD=openc3password
OPENC3_SR_REDIS_USERNAME=scriptrunner
OPENC3_SR_REDIS_PASSWORD=scriptrunnerpassword
```

The healthcheck user has no password, but is limited to the `cluster info`, and `ping` commands and is used by services during startup to wait for Redis to be up before initializing themselves.

The admin user is not currently used but is available if Redis admin commands are needed.

## Minio

The Minio container needs to be given a root user and password through environment variables at startup. If not given they default to minioadmin:minioadmin. Additionally a separate user with less permissions is created for use by ScriptRunner. These variables exist in the .env file:

```sh
OPENC3_BUCKET_USERNAME=openc3minio
OPENC3_BUCKET_PASSWORD=openc3miniopassword
OPENC3_SR_BUCKET_USERNAME=scriptrunnerminio
OPENC3_SR_BUCKET_PASSWORD=scriptrunnerminiopassword
```

## Postgres

Postgres is currently only used as the backing store for Keycloak. It needs an account that Keycloak can use to access it. These variables exist in the .env file:

```sh
KC_DB_USERNAME=keycloak
KC_DB_PASSWORD=keycloak123
```

## Keycloak

Keycloak requires a specified admin user name and password that is used on its first startup. After first init, these variables are unused and the credentials are read from Postgres. The following exist in the .env file to set the initial credentials:

```sh
KEYCLOAK_ADMIN=admin
KEYCLOAK_ADMIN_PASSWORD=admin
```

## COSMOS APIs

The COSMOS CmdTlmApi and ScriptRunnerApi require a JWT token retrieved from Keycloak for authentication and authorization. Keycloak is configured by default to create these tokens with a 5 minute lifetime that limits damage should they be compromised. The COSMOS Keycloak configuration comes with four default user accounts: admin, operator, approver, and viewer.

```sh
SECRET_KEY_BASE
```

# Recommended Securing Process

## Traefik

Before exposing COSMOS to the private network, Traefik should be configured to use SSL.

1. Request SSL Certificates from your IT department for the hostname of the COSMOS server.
1. Copy your public SSL certicate to `./openc3-enterprise-traefik/cert.crt`
1. Copy your private SSL certicate to `./openc3-enterprise-traefik/cert.key`
1. Update permissions on the SSL certificates to user readonly (Linux host only)
    ```sh
    chmod 600 ./openc3-enterprise-traefik/cert.*
    ```
1. Edit compose.yaml
   - Comment out this openc3-traefik line: `./openc3-enterprise-traefik/traefik.yaml:/etc/traefik/traefik.yaml:z`
   - Uncomment this openc3-traefik line: `./openc3-enterprise-traefik/traefik-ssl.yaml:/etc/traefik/traefik.yaml`
   - Uncomment this openc3-traefik line: `./openc3-enterprise-traefik/cert.key:/etc/traefik/cert.key`
   - Uncomment this openc3-traefik line: `./openc3-enterprise-traefik/cert.crt:/etc/traefik/cert.crt`
   - Edit the openc3-keycloak section and change KC_HOSTNAME to your domain and KC_HOSTNAME_PORT to -1
   - If you are able to run as the standard browser ports 80/443, edit compose.yaml:
     - Comment out this openc3-traefik line: `127.0.0.1:2900:80`
     - Comment out this openc3-traefik line: `127.0.0.1:2943:443`
     - Uncomment out this openc3-traefik line: `80:80`
     - Uncomment out this openc3-traefik line: `443:443`
   - If you are unable to run as the standard ports, at least remove 127.0.0.1 from the following two lines:
     - Remove 127.0.0.1 from this openc3-traefik line: `127.0.0.1:2900:80`
     - Remove 127.0.0.1 from this openc3-traefik line: `127.0.0.1:2943:443`
1. Edit ./openc3-enterprise-traefik/traefik-ssl.yaml
   - Update line 22 to your domain: `main: "mydomain.com"`

## Redis

1. Change the password for each of the three accounts with passwords in the users.acl file. Use the following to calculate the password hashes:
    ```
    ./openc3.sh util hash my_password_here
    ```
1. Update permissions on the users.acl file to user readonly (Linux host only)
    ```
    chmod 600 ./openc3-enterprise-redis/users.acl
    ```
1. Remember the passwords you set in step 1, because they need to also be set in environment variables in the .env of the host environment (cleartext not hashes).

## Other Credentials

1. Change the .env file to be user read only (Linux Host Only):
    ```
    chmod 600 .env
    ```
1. The following steps will allow you to run COSMOS with no cleartext passwords saved to disk. However, it isn’t the most friendly solution, and generally just making the file user readonly should be sufficient security.
1. If you don’t want to leave clear passwords in the .env file then you can remove the following lines from that file (just the passwords, or both passwords and usernames):
    ```
    OPENC3_REDIS_USERNAME
    OPENC3_REDIS_PASSWORD
    OPENC3_SR_REDIS_USERNAME
    OPENC3_SR_REDIS_PASSWORD
    OPENC3_BUCKET_USERNAME
    OPENC3_BUCKET_PASSWORD
    OPENC3_SR_BUCKET_USERNAME
    OPENC3_SR_BUCKET_PASSWORD
    KC_DB_USERNAME
    KC_DB_PASSWORD
    KEYCLOAK_ADMIN
    KEYCLOAK_ADMIN_PASSWORD
    OPENC3_SERVICE_PASSWORD
    SECRET_KEY_BASE
    ```
1. Each of these variables must be set before starting cosmos. You can do this with export lines:
    ```
    export OPENC3_REDIS_USERNAME=openc3 # must match users.acl
    export OPENC3_REDIS_PASSWORD=openc3password # must be cleartext of hash in users.acl
    ...
    ```
1. Or you can pass the values to the ./openc3.sh run call like:
    ```
    OPENC3_REDIS_USERNAME=openc3 OPENC3_REDIS_PASSWORD=openc3password OTHER_ONES_HERE ./openc3.sh run
    ```
1. Whatever you do, don’t lose the values! Write them down or save them somewhere secure as you will need them whenever stopping or starting.

## Keycloak

1. Start COSMOS as discussed in the above section.
1. Perform an initial login to Keycloak be navigating to `localhost:2900/auth` (or whatever domain/port you have configured)
1. Login with the initial Keycloak username and password specified by KEYCLOAK_ADMIN and KEYCLOAK_ADMIN_PASSWORD
   - Change the admin password in the Keycloak UI on the master realm
   - Switch to the openc3 realm
   - Update the user accounts – Delete the accounts or change their passwords to new values
   - Create any other user accounts you need and assign the appropriate roles.
   - See our other COSMOS Enterprise documentation for full directions on using Keycloak
