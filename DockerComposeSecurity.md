# COSMOS Enterprise Security Considerations Running with Docker Compose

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

## Overview

This document provides project-specific security configuration instructions for COSMOS Enterprise when running with Docker Compose.

For comprehensive documentation on COSMOS security concepts, credentials, and best practices, see the [Security documentation](https://docs.openc3.com/docs/getting-started/security).

## Security Architecture

### Recommended Configuration

COSMOS is a web application best used with client browsers running on separate machines from the COSMOS server. This diagram shows the recommended configuration:

![Public Config](images/public_config.png)

Note that this configuration requires changing the default Traefik service port configuration in compose.yaml to open Traefik to the network and to configure SSL certificates.

### Local Only Configuration

By default, compose.yaml only configures Traefik to listen on localhost (127.0.0.1). This keeps COSMOS off the network and is only vulnerable to local users of the host computer.

![Local Config](images/local_config.png)

## Credentials Reference

For detailed explanations of all COSMOS credentials (Redis, MinIO, SERVICE_PASSWORD, SECRET_KEY_BASE, users.acl), see the [Security documentation](https://docs.openc3.com/docs/getting-started/security).

### COSMOS Enterprise Additional Credentials

COSMOS Enterprise has additional credentials for Keycloak and PostgreSQL:

#### PostgreSQL (Keycloak Database)

PostgreSQL is the backing store for Keycloak. These variables exist in the .env file:

```sh
KC_DB_USERNAME=keycloak
KC_DB_PASSWORD=keycloak123
```

#### Keycloak

Keycloak requires an admin username and password on first startup. After initialization, credentials are read from PostgreSQL:

```sh
KEYCLOAK_ADMIN=admin
KEYCLOAK_ADMIN_PASSWORD=admin
```

#### COSMOS APIs (Enterprise)

The COSMOS APIs require a JWT token from Keycloak for authentication. Keycloak creates tokens with a 5-minute lifetime. Default user accounts: admin, operator, approver, and viewer.

## Securing Your Deployment

### Step 1: Configure SSL/TLS (Traefik)

Before exposing COSMOS to the network, configure Traefik to use SSL:

1. Request SSL certificates from your IT department for the hostname of the COSMOS server.
2. Copy your public SSL certificate to `./openc3-enterprise-traefik/cert.crt`
3. Copy your private SSL certificate to `./openc3-enterprise-traefik/cert.key`
4. Update permissions on the SSL certificates (Linux only):
   ```sh
   chmod 600 ./openc3-enterprise-traefik/cert.*
   ```
5. Edit compose.yaml:
   - Comment out: `./openc3-enterprise-traefik/traefik.yaml:/etc/traefik/traefik.yaml:z`
   - Uncomment: `./openc3-enterprise-traefik/traefik-ssl.yaml:/etc/traefik/traefik.yaml`
   - Uncomment: `./openc3-enterprise-traefik/cert.key:/etc/traefik/cert.key`
   - Uncomment: `./openc3-enterprise-traefik/cert.crt:/etc/traefik/cert.crt`
   - Edit the openc3-keycloak section and change KC_HOSTNAME to your domain and KC_HOSTNAME_PORT to -1
   - If using standard ports 80/443:
     - Comment out: `127.0.0.1:2900:80`
     - Comment out: `127.0.0.1:2943:443`
     - Uncomment: `80:80`
     - Uncomment: `443:443`
   - If unable to use standard ports, remove `127.0.0.1` from the port lines to expose to the network.
6. Edit `./openc3-enterprise-traefik/traefik-ssl.yaml`:
   - Update line 22 to your domain: `main: "mydomain.com"`

### Step 2: Change Redis Passwords

1. Generate password hashes:
   ```
   ./openc3.sh util hash my_password_here
   ```
2. Update `openc3-enterprise-redis/users.acl` with new hashes for openc3, scriptrunner, and admin users.
3. Update permissions (Linux only):
   ```
   chmod 600 ./openc3-enterprise-redis/users.acl
   ```
4. Update `.env` with the cleartext passwords (must match the hashes).

See the [Security documentation](https://docs.openc3.com/docs/getting-started/security#changing-redis-passwords) for detailed instructions.

### Step 3: Change Other Credentials

1. Set `.env` file permissions (Linux only):
   ```
   chmod 600 .env
   ```
2. Change passwords in `.env`:
   - `OPENC3_BUCKET_PASSWORD` and `OPENC3_SR_BUCKET_PASSWORD`
   - `OPENC3_SERVICE_PASSWORD`
   - `SECRET_KEY_BASE` (generate with `openssl rand -hex 64`)
   - `KC_DB_PASSWORD`
   - `KEYCLOAK_ADMIN_PASSWORD`

3. Optionally, remove passwords from `.env` and pass them as environment variables at runtime:
   ```
   OPENC3_REDIS_PASSWORD=mypassword ./openc3.sh run
   ```

### Step 4: Configure Keycloak

1. Start COSMOS
2. Navigate to `localhost:2900/auth` (or your configured domain/port)
3. Login with KEYCLOAK_ADMIN credentials
4. Change the admin password in the Keycloak UI (master realm)
5. Switch to the openc3 realm
6. Update or delete the default user accounts (admin, operator, approver, viewer)
7. Create user accounts as needed and assign appropriate roles

See [Keycloak Configuration](./KeycloakConfiguration.md) for detailed instructions.
