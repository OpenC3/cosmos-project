# Amazon Web Services (AWS) with Kubernetes

Running OpenC3 COSMOS Enterprise on AWS utilizes the EKS (Elastic Kubernetes Service) as well as S3 storage among other services. OpenC3 has created a Cloud Formation script to deploy the basic set of services which OpenC3 COSMOS Enterprise requires to run. You can either integrate this script into your own deployment strategy or ensure that you already have similar services configured and ready for the Helm chart to be deployed.

## Installation

Install to AWS by following the [AWS README](https://github.com/OpenC3/cosmos-enterprise/blob/main/cloud/aws/README.md).

This describes installing the AWS CLI, creating the Cloud Formation stack, creating the AWS Certificate, configuring kubectl and installing the initial helm charts.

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

Once everything has been deployed and the pods are running, go to AWS EC2 Load Balancers. You will see that the helm deployment has created a Load Balancer called `cosmos-lb`. Copy the DNS name and go back to your DNS settings to create a CNAME record that points from your domain (aws.openc3.com in this example) to the Load Balancer DNS name.

You can now load your domain (https://<DOMAIN>/auth/admin/master/console) and start [configuring Keycloak](KeycloakConfiguration.md).
