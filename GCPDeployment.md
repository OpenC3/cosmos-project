# Google Cloud Platform (GCP) with Kubernetes

Running OpenC3 COSMOS Enterprise on GCP utilizes GKE (Google Kubernetes Engine) as well as Ingress into the cluster among other services. OpenC3 has created Terraform scripts to deploy the basic set of services which OpenC3 COSMOS Enterprise requires to run. You can either integrate these scripts into your own deployment strategy or ensure that you already have similar services configured and ready for the Helm chart to be deployed.

## Initial Configuration

Install the gcloud client.

Mac OS (homebrew):
```bash
brew install --cask google-cloud-sdk
```

Windows (chocolatey):
```bash
choco install gcloudsdk
```

Initialize the client:
```bash
gcloud init
gcloud auth application-default login
gcloud services enable container.googleapis.com
```

If you have another OS or don't want to use homebrew or chocolatey, Google has installation instructions here: https://cloud.google.com/sdk/docs/install#installation_instructions

Also ensure you have kubectl installed and in your path.

## GCP Configuration

Click the Link next to the Google Cloud to bring up the new project dialog.

![GCP Link](./images/gcp_link.png)

Create a new project with the project name set to your program.

![GCP New Project](./images/gcp_new_project.png)

Go to the APIs & Services / Enabled APIs & services

![GCP Enable Services](./images/gcp_enable_services.png)

Scroll down and ensure the Compute Engine API, Cloud Storage API, IAM Service Account Credentials API, Identity and Access Management (IAM) API, and Kubernetes Engine API are all enabled. Click each one and Enable.

Ensure you're working with this new project by setting the gcloud project:
```bash
gcloud config set project enterprise-demo-366919
```

## Configure Terraform

NOTE: The terraform modules live at `cosmos-enterprise/terraform/gcp`. Follow the [README](https://github.com/OpenC3/cosmos-enterprise/blob/main/terraform/gcp/README.md) to get the cluster deployed.

## Enterprise Helm Charts

There are 3 helm charts that install the full COSMOS Enterprise and they are:

* openc3-nfs - Network file storage chart that creates a NFS volume
* openc3-db - Installs the COSMOS databases: Minio, Postgresql and Redis
* openc3 - Installs the remaining COSMOS Enterprise software

### Openc3-nfs

First examine the openc3-nfs values at https://github.com/OpenC3/cosmos-enterprise/blob/main/openc3-helm/openc3-nfs/ci/cloud-values.yaml

```yaml
global:
  # Modify to your own DNS record
  cosmosDomain: aws.openc3.com
  image:
    registry: ghcr.io
    namespace: openc3
    pullSecrets:
      - name: registry
```

You will want to change the `cosmosDomain` to your own domain and potentially update the registry if you've deployed the containers to a local registry (for example if you're airgapped).

### openc3-db

Next examine the openc3-db values at https://github.com/OpenC3/cosmos-enterprise/blob/main/openc3-helm/openc3-db/ci/aws-values.yaml.

You will want to change the `cosmosDomain` again and potentially the registry but otherwise the only other option is whether to use Redis or Redis Cluster. Redis Cluster is necessary for heavy Enterprise loads of dozens of targets. Please contact OpenC3 at support@openc3.com for more information.

### openc3

Next examine the openc3 values at https://github.com/OpenC3/cosmos-enterprise/blob/main/openc3-helm/openc3/ci/aws-values.yaml or https://github.com/OpenC3/cosmos-enterprise/blob/main/openc3-helm/openc3/ci/aws-gov-values.yaml.

You will want to change the `cosmosDomain` again and potentially the registry. You also need to update the bucket names, `cloud:aws`, `serviceAccount:annotations`, `aws:certArn`, and grafana and keycloak URLs to match your domain.

## Deploy Helm Charts

Follow the instructions in the [Helm README](https://github.com/OpenC3/cosmos-enterprise/blob/main/openc3-helm/README.md) utilizing the "Initial steps" and the "Development in the cloud" section. This will describe setting up the helm repo, creating a namespace, installing the registry secret and deploying the helm charts.

Once everything has been deployed and the pods are running ensure the GCP certificate has been provisioned:

```bash
kubectl describe managedcertificate openc3-cert | grep "Certificate Status"
```

Wait for the Certificate Status to go from "Provisioning" to "Active". At this point you can hit your DNS entry (https://<DOMAIN>/auth/admin/master/console) and start [configuring Keycloak](KeycloakConfiguration.md).
