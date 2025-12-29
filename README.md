# OpenC3 COSMOS Enterprise Project

This git repo is used as a starting point for running and configuring OpenC3 COSMOS Enterprise for your specific project. It includes the necessary scripts to run OpenC3 COSMOS Enterprise, but does not come with all the source code and relies on running released containers rather than building containers from source. This is the recommended starting place for any project who wants to use OpenC3 COSMOS Enterprise, but not develop the core system.

## Prerequisites

Installing OpenC3 COSMOS Enterprise is very similar to installing OpenC3 COSMOS. The Enterprise containers are stored here as [Packages](https://github.com/orgs/OpenC3/packages?repo_name=openc3-cosmos-enterprise) rather than on Docker Hub. Cloning the Enterprise Github repositories and accessing the Enterprise Docker containers requires a Github Personal Access Token. Note: The user account creating the token has to have been granted access by [OpenC3 Support](email:support@openc3.com) before the token will work on OpenC3 Repos.

1.  Create a [Personal Access Token](https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/creating-a-personal-access-token). Make sure to click the "repo" box and the "read:packages" box.

1.  Save the PAT as an environment variable. You might want to put this in your .bashrc or .zshrc on unix platforms. Or just an environment variable on Windows.

        export GITHUB_PAT=YOUR_TOKEN

1.  Authenticate to Github Packages registry

        $ echo $GITHUB_PAT | docker login ghcr.io -u USERNAME --password-stdin
        > Login Succeeded

or on Windows:

         echo %GITHUB_PAT% | docker login ghcr.io -u USERNAME --password-stdin

1.  Once you've seen "Login Succeeded", you should be good to go for all the scenarios below.

## Quick Start

1. git clone https://github.com/openc3/cosmos-enterprise-project.git cosmos-myprojectname
2. Checkout the version tag you want.
   ```
   git checkout v6.9.1
   ```
3. Start OpenC3 COSMOS
   - On Linux/Mac: ./openc3.sh run
   - On Windows: openc3.bat run
4. After approximately 2 minutes, open a web browser to http://localhost:2900/auth/
   - If you run "docker ps", you can watch until the openc3-cosmos-enterprise-init container completes, at which point the system should be fully configured and ready to use.
5. Start using COSMOS Enterprise with the built-in users: admin, operator, viewer, approver.

> [!IMPORTANT]
> Before exposing COSMOS to the network please read the [Docker Compose Security](./DockerComposeSecurity.md) document.
>

## Run without the Demo project

1. Edit .env and remove the OPENC3_DEMO line
2. If you have already ran with the demo also uninstall the demo plugin from the Admin tool.

## Upgrade to a Specific Version

See [Upgrading](https://docs.openc3.com/docs/getting-started/upgrading) for more information.

1. Stop OpenC3
   - On Linux/Mac: `./openc3.sh stop`
   - On Windows: `openc3.bat stop`
2. Upgrade to the requested version
   - On Linux/Mac: `./openc3.sh upgrade v6.9.2`
   - On Windows: `openc3.bat ugprade v6.9.2`
3. Start OpenC3
   - On Linux/Mac: `./openc3.sh run`
   - On Windows: `openc3.bat run`

## Change all default credentials and secrets

1. Edit .env and change:
   1. SECRET_KEY_BASE
   2. OPENC3_SERVICE_PASSWORD
   3. OPENC3_REDIS_PASSWORD
   4. OPENC3_BUCKET_PASSWORD
   5. OPENC3_SR_REDIS_PASSWORD
   6. OPENC3_SR_BUCKET_PASSWORD
2. Edit ./openc3-enterprise-redis/users.acl and change the password for each account. Note passwords for openc3/scriptrunner must match the REDIS passwords in the .env file:
   1. openc3
   2. admin
   3. scriptrunner
3. Edit any passwords in compose.yaml

Passwords stored in `./openc3-redis/users.acl` use a sha256 hash.
To generate a new hash use the following method, and then copy / paste into users.acl

```bash
echo -n 'adminpassword' | openssl dgst -sha256
SHA2-256(stdin)= 749f09bade8aca755660eeb17792da880218d4fbdc4e25fbec279d7fe9f65d70
```

## Documentation

- [AWS Deployment](./AWSDeployment.md) - Deploy COSMOS Enterprise on AWS
- [GCP Deployment](./GCPDeployment.md) - Deploy COSMOS Enterprise on Google Cloud Platform
- [Docker Compose Security](./DockerComposeSecurity.md) - Security considerations for Docker Compose deployments
- [Keycloak Configuration](./KeycloakConfiguration.md) - Configure Keycloak authentication
- [Network Configuration](./NetworkConfiguration.md) - Open COSMOS to the network with SSL/TLS
