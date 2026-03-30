#!/bin/bash

set -e

if ! command -v docker &> /dev/null
then
  if command -v podman &> /dev/null
  then
    function docker() {
      podman $@
      return $?
    }
  else
    echo "Neither docker nor podman found!!!"
    exit 1
  fi
fi

usage() {
  echo "Usage: $1 [encode, hash, save, load, tag, push, pull, clean, hostsetup]" >&2
  echo "*  encode: encode a string to base64" >&2
  echo "*  hash: hash a string using SHA-256" >&2
  echo "*  save: save images to a tar file" >&2
  echo "*  load: load images from a tar file" >&2
  echo "*  tag: tag images" >&2
  echo "*  push: push images" >&2
  echo "*  pull: pull images from a registry" >&2
  echo "*  clean: remove node_modules, coverage, etc" >&2
  echo "*  hostsetup: configure host for redis" >&2
  echo "*  hostenter: sh into vm host" >&2
  exit 1
  return 1
}

pull_images() {
  if [[ "$#" -lt 1 ]]; then
    echo "Usage: pull <TAG> [REPO] [NAMESPACE] [SUFFIX]" >&2
    echo "e.g. pull 7.0.0" >&2
    echo "e.g. pull 7.0.0 ghcr.io openc3" >&2
    exit 1
  fi
  tag=$1
  repo=${2:-ghcr.io}
  namespace=${3:-openc3}
  suffix=""
  if [[ -n "$4" ]]; then
    suffix=$4
  fi

  set -x
  docker pull $repo/$namespace/openc3-cosmos-enterprise-cmd-tlm-api$suffix:$tag
  docker pull $repo/$namespace/openc3-cosmos-enterprise-init$suffix:$tag
  docker pull $repo/$namespace/openc3-cosmos-enterprise-script-runner-api$suffix:$tag
  docker pull $repo/$namespace/openc3-enterprise-buckets$suffix:$tag
  docker pull $repo/$namespace/openc3-enterprise-gem$suffix:$tag
  docker pull $repo/$namespace/openc3-enterprise-grafana$suffix:$tag
  docker pull $repo/$namespace/openc3-enterprise-keycloak$suffix:$tag
  docker pull $repo/$namespace/openc3-enterprise-metrics$suffix:$tag
  docker pull $repo/$namespace/openc3-enterprise-nfs$suffix:$tag
  docker pull $repo/$namespace/openc3-enterprise-operator$suffix:$tag
  docker pull $repo/$namespace/openc3-enterprise-postgresql$suffix:$tag
  docker pull $repo/$namespace/openc3-enterprise-redis$suffix:$tag
  docker pull $repo/$namespace/openc3-enterprise-traefik$suffix:$tag
  docker pull $repo/$namespace/openc3-enterprise-tsdb$suffix:$tag
  set +x
}

save_tar() {
  if [[ "$#" -lt 3 ]]; then
    echo "Usage: save <REPO> <NAMESPACE> <TAG> <SUFFIX>" >&2
    echo "e.g. save ghcr.io openc3 5.1.0" >&2
  fi
  repo=$1
  namespace=$2
  tag=$3
  suffix=""
  if [[ -n "$4" ]]; then
    suffix=$4
  fi
  mkdir -p tmp

  set -x
  docker pull $repo/$namespace/openc3-cosmos-enterprise-cmd-tlm-api$suffix:$tag
  docker pull $repo/$namespace/openc3-cosmos-enterprise-init$suffix:$tag
  docker pull $repo/$namespace/openc3-cosmos-enterprise-script-runner-api$suffix:$tag
  docker pull $repo/$namespace/openc3-enterprise-buckets$suffix:$tag
  docker pull $repo/$namespace/openc3-enterprise-gem$suffix:$tag
  docker pull $repo/$namespace/openc3-enterprise-grafana$suffix:$tag
  docker pull $repo/$namespace/openc3-enterprise-keycloak$suffix:$tag
  docker pull $repo/$namespace/openc3-enterprise-metrics$suffix:$tag
  docker pull $repo/$namespace/openc3-enterprise-nfs$suffix:$tag
  docker pull $repo/$namespace/openc3-enterprise-operator$suffix:$tag
  docker pull $repo/$namespace/openc3-enterprise-postgresql$suffix:$tag
  docker pull $repo/$namespace/openc3-enterprise-redis$suffix:$tag
  docker pull $repo/$namespace/openc3-enterprise-traefik$suffix:$tag
  docker pull $repo/$namespace/openc3-enterprise-tsdb$suffix:$tag

  docker save $repo/$namespace/openc3-cosmos-enterprise-cmd-tlm-api$suffix:$tag -o tmp/openc3-cosmos-enterprise-cmd-tlm-api$suffix-$tag.tar
  docker save $repo/$namespace/openc3-cosmos-enterprise-init$suffix:$tag -o tmp/openc3-cosmos-enterprise-init$suffix-$tag.tar
  docker save $repo/$namespace/openc3-cosmos-enterprise-script-runner-api$suffix:$tag -o tmp/openc3-cosmos-enterprise-script-runner-api$suffix-$tag.tar
  docker save $repo/$namespace/openc3-enterprise-buckets$suffix:$tag -o tmp/openc3-enterprise-buckets$suffix-$tag.tar
  docker save $repo/$namespace/openc3-enterprise-gem$suffix:$tag -o tmp/openc3-enterprise-gem$suffix-$tag.tar
  docker save $repo/$namespace/openc3-enterprise-grafana$suffix:$tag -o tmp/openc3-enterprise-grafana$suffix-$tag.tar
  docker save $repo/$namespace/openc3-enterprise-keycloak$suffix:$tag -o tmp/openc3-enterprise-keycloak$suffix-$tag.tar
  docker save $repo/$namespace/openc3-enterprise-metrics$suffix:$tag -o tmp/openc3-enterprise-metrics$suffix-$tag.tar
  docker save $repo/$namespace/openc3-enterprise-nfs$suffix:$tag -o tmp/openc3-enterprise-nfs$suffix-$tag.tar
  docker save $repo/$namespace/openc3-enterprise-operator$suffix:$tag -o tmp/openc3-enterprise-operator$suffix-$tag.tar
  docker save $repo/$namespace/openc3-enterprise-postgresql$suffix:$tag -o tmp/openc3-enterprise-postgresql$suffix-$tag.tar
  docker save $repo/$namespace/openc3-enterprise-redis$suffix:$tag -o tmp/openc3-enterprise-redis$suffix-$tag.tar
  docker save $repo/$namespace/openc3-enterprise-traefik$suffix:$tag -o tmp/openc3-enterprise-traefik$suffix-$tag.tar
  docker save $repo/$namespace/openc3-enterprise-tsdb$suffix:$tag -o tmp/openc3-enterprise-tsdb$suffix-$tag.tar
  set +x
  return 0
}

load_tar() {
  if [[ -z "$1" ]]; then
    tag="latest"
  else
    tag=$1
  fi
  suffix=""
  if [[ -n "$2" ]]; then
    suffix=$2
  fi
  set -x
  docker load -i tmp/openc3-cosmos-enterprise-cmd-tlm-api$suffix-$tag.tar
  docker load -i tmp/openc3-cosmos-enterprise-init$suffix-$tag.tar
  docker load -i tmp/openc3-cosmos-enterprise-script-runner-api$suffix-$tag.tar
  docker load -i tmp/openc3-enterprise-buckets$suffix-$tag.tar
  docker load -i tmp/openc3-enterprise-gem$suffix-$tag.tar
  docker load -i tmp/openc3-enterprise-grafana$suffix-$tag.tar
  docker load -i tmp/openc3-enterprise-keycloak$suffix-$tag.tar
  docker load -i tmp/openc3-enterprise-metrics$suffix-$tag.tar
  docker load -i tmp/openc3-enterprise-nfs$suffix-$tag.tar
  docker load -i tmp/openc3-enterprise-operator$suffix-$tag.tar
  docker load -i tmp/openc3-enterprise-postgresql$suffix-$tag.tar
  docker load -i tmp/openc3-enterprise-redis$suffix-$tag.tar
  docker load -i tmp/openc3-enterprise-traefik$suffix-$tag.tar
  docker load -i tmp/openc3-enterprise-tsdb$suffix-$tag.tar
  set +x
  return 0
}

tag() {
  if [[ "$#" -lt 4 ]]; then
    echo "Usage: tag <REPO1> <REPO2> <NAMESPACE1> <TAG1> <NAMESPACE2> <TAG2> <SUFFIX>" >&2
    echo "e.g. tag ghcr.io localhost:12345 openc3 latest" >&2
    echo "Note: NAMESPACE2 and TAG2 default to NAMESPACE1 and TAG1 if not given" >&2
    exit 1
  fi

  repo1=$1
  repo2=$2
  namespace1=$3
  tag1=$4
  namespace2=$namespace1
  if [[ -n "$5" ]]; then
    namespace2=$5
  fi
  tag2=$tag1
  if [[ -n "$6" ]]; then
    tag2=$6
  fi
  suffix=""
  if [[ -n "$7" ]]; then
    suffix=$7
  fi

  set -x
  docker tag $repo1/$namespace1/openc3-cosmos-enterprise-cmd-tlm-api$suffix:$tag1 $repo2/$namespace2/openc3-cosmos-enterprise-cmd-tlm-api$suffix:$tag2
  docker tag $repo1/$namespace1/openc3-cosmos-enterprise-init$suffix:$tag1 $repo2/$namespace2/openc3-cosmos-enterprise-init$suffix:$tag2
  docker tag $repo1/$namespace1/openc3-cosmos-enterprise-script-runner-api$suffix:$tag1 $repo2/$namespace2/openc3-cosmos-enterprise-script-runner-api$suffix:$tag2
  docker tag $repo1/$namespace1/openc3-enterprise-buckets$suffix:$tag1 $repo2/$namespace2/openc3-enterprise-buckets$suffix:$tag2
  docker tag $repo1/$namespace1/openc3-enterprise-gem$suffix:$tag1 $repo2/$namespace2/openc3-enterprise-gem$suffix:$tag2
  docker tag $repo1/$namespace1/openc3-enterprise-grafana$suffix:$tag1 $repo2/$namespace2/openc3-enterprise-grafana$suffix:$tag2
  docker tag $repo1/$namespace1/openc3-enterprise-keycloak$suffix:$tag1 $repo2/$namespace2/openc3-enterprise-keycloak$suffix:$tag2
  docker tag $repo1/$namespace1/openc3-enterprise-metrics$suffix:$tag1 $repo2/$namespace2/openc3-enterprise-metrics$suffix:$tag2
  docker tag $repo1/$namespace1/openc3-enterprise-nfs$suffix:$tag1 $repo2/$namespace2/openc3-enterprise-nfs$suffix:$tag2
  docker tag $repo1/$namespace1/openc3-enterprise-operator$suffix:$tag1 $repo2/$namespace2/openc3-enterprise-operator$suffix:$tag2
  docker tag $repo1/$namespace1/openc3-enterprise-postgresql$suffix:$tag1 $repo2/$namespace2/openc3-enterprise-postgresql$suffix:$tag2
  docker tag $repo1/$namespace1/openc3-enterprise-redis$suffix:$tag1 $repo2/$namespace2/openc3-enterprise-redis$suffix:$tag2
  docker tag $repo1/$namespace1/openc3-enterprise-traefik$suffix:$tag1 $repo2/$namespace2/openc3-enterprise-traefik$suffix:$tag2
  docker tag $repo1/$namespace1/openc3-enterprise-tsdb$suffix:$tag1 $repo2/$namespace2/openc3-enterprise-tsdb$suffix:$tag2
  set +x
  return 0
}

push() {
  if [[ "$#" -lt 3 ]]; then
    echo "Usage: push <REPO> <NAMESPACE> <TAG> <SUFFIX>" >&2
    echo "e.g. push localhost:12345 openc3 latest" >&2
    exit 1
  fi
  repo=$1
  namespace=$2
  tag=$3
  suffix=""
  if [[ -n "$4" ]]; then
    suffix=$4
  fi

  set -x
  docker push $repo/$namespace/openc3-cosmos-enterprise-cmd-tlm-api$suffix:$tag
  docker push $repo/$namespace/openc3-cosmos-enterprise-init$suffix:$tag
  docker push $repo/$namespace/openc3-cosmos-enterprise-script-runner-api$suffix:$tag
  docker push $repo/$namespace/openc3-enterprise-buckets$suffix:$tag
  docker push $repo/$namespace/openc3-enterprise-gem$suffix:$tag
  docker push $repo/$namespace/openc3-enterprise-grafana$suffix:$tag
  docker push $repo/$namespace/openc3-enterprise-keycloak$suffix:$tag
  docker push $repo/$namespace/openc3-enterprise-metrics$suffix:$tag
  docker push $repo/$namespace/openc3-enterprise-nfs$suffix:$tag
  docker push $repo/$namespace/openc3-enterprise-operator$suffix:$tag
  docker push $repo/$namespace/openc3-enterprise-postgresql$suffix:$tag
  docker push $repo/$namespace/openc3-enterprise-redis$suffix:$tag
  docker push $repo/$namespace/openc3-enterprise-traefik$suffix:$tag
  docker push $repo/$namespace/openc3-enterprise-tsdb$suffix:$tag
  set +x
  return 0
}

clean_files() {
  find . -type d -name "node_modules" | xargs -I {} echo "Removing {}"; rm -rf {}
  find . -type d -name "coverage" | xargs -I {} echo "Removing {}"; rm -rf {}
  # Prompt for removing pnpm-lock.yaml files
  find . -type f -name "pnpm-lock.yaml" | xargs -I {} rm -i {}
  # Prompt for removing Gemfile.lock files
  find . -type f -name "Gemfile.lock" | xargs -I {} rm -i {}
  return 0
}

if [[ "$#" -eq 0 ]]; then
  usage $0
fi

case $1 in
  encode )
    echo -n $2 | base64
    ;;
  hash )
    echo -n $2 | shasum -a 256 | sed 's/-//'
    ;;
  pull )
    pull_images "${@:2}"
    ;;
  save )
    save_tar "${@:2}"
    ;;
  load )
    load_tar "${@:2}"
    ;;
  tag )
    tag "${@:2}"
    ;;
  push )
    push "${@:2}"
    ;;
  clean )
    clean_files
    ;;
  hostsetup )
    if [[ "$#" -ne 4 ]]; then
      echo "Usage: hostsetup <REPO> <NAMESPACE> <TAG>" >&2
      echo "e.g. hostsetup ghcr.io openc3 latest" >&2
      exit 1
    fi
    repo=$2
    namespace=$3
    tag=$4
    docker run --rm --privileged --pid=host --entrypoint='' --user root $repo/$namespace/openc3-enterprise-operator:$tag nsenter -t 1 -m -u -n -i -- sh -c "echo never > /sys/kernel/mm/transparent_hugepage/enabled"
    docker run --rm --privileged --pid=host --entrypoint='' --user root $repo/$namespace/openc3-enterprise-operator:$tag nsenter -t 1 -m -u -n -i -- sh -c "echo never > /sys/kernel/mm/transparent_hugepage/defrag"
    docker run --rm --privileged --pid=host --entrypoint='' --user root $repo/$namespace/openc3-enterprise-operator:$tag nsenter -t 1 -m -u -n -i -- sh -c "sysctl -w vm.max_map_count=262144"
    ;;
  hostenter )
    docker run -it --rm --privileged --pid=host ${OPENC3_DEPENDENCY_REGISTRY}/alpine:${ALPINE_VERSION}.${ALPINE_BUILD} nsenter -t 1 -m -u -n -i sh
    ;;
  * )
    usage $0
    ;;
esac
