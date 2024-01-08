#!/bin/bash

# This script is designed to migrate from OpenC3 COSMOS Enterprise 5.12.0 to 5.13.0 from a cosmos-enterprise-project folder

# You must set an environment variable for GITHUB_PAT before running this script

# You must run this script as the same user as you usually run COSMOS

# Note this script is designed for docker and would need to change the user_id to a hardcoded 0 for rootless podman
# And probably replace "docker" with "podman" everywhere

# This is potentially risky and you should backup all of your docker volumes before continuing. Details on how to backup
# docker volumes can be found here: https://docs.docker.com/storage/volumes/#back-up-a-volume

# Legal Notice:

# THE SOFTWARE IS PROVIDED “AS IS”, WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED,
# INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR
# PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE
# FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE,
# ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

if [[ -z "$GITHUB_PAT" ]]; then
    echo "Error: Must provide GITHUB_PAT in environment" 1>&2
    exit 1
fi

# Stop running
./openc3.sh stop

# Update relevant 5.13.0 files - You could also do this manually
curl -G -H "Authorization: Bearer $GITHUB_PAT" https://raw.githubusercontent.com/OpenC3/cosmos-enterprise-project/v5.13.0/compose.yaml > ./compose.yaml
curl -G -H "Authorization: Bearer $GITHUB_PAT" https://raw.githubusercontent.com/OpenC3/cosmos-enterprise-project/v5.13.0/openc3-enterprise-traefik/traefik-allow-http.yaml > ./openc3-enterprise-traefik/traefik-allow-http.yaml
curl -G -H "Authorization: Bearer $GITHUB_PAT" https://raw.githubusercontent.com/OpenC3/cosmos-enterprise-project/v5.13.0/openc3-enterprise-traefik/traefik-letsencrypt.yaml > ./openc3-enterprise-traefik/traefik-letsencrypt.yaml
curl -G -H "Authorization: Bearer $GITHUB_PAT" https://raw.githubusercontent.com/OpenC3/cosmos-enterprise-project/v5.13.0/openc3-enterprise-traefik/traefik-ssl.yaml > ./openc3-enterprise-traefik/traefik-ssl.yaml
curl -G -H "Authorization: Bearer $GITHUB_PAT" https://raw.githubusercontent.com/OpenC3/cosmos-enterprise-project/v5.13.0/openc3-enterprise-traefik/traefik.yaml > ./openc3-enterprise-traefik/traefik.yaml
curl -G -H "Authorization: Bearer $GITHUB_PAT" https://raw.githubusercontent.com/OpenC3/cosmos-enterprise-project/v5.13.0/.env > ./.env

# Determine current directory for docker compose naming of volumes
currentdir=${PWD##*/}

# Get current user id
userid=`id -u`

# Adjust file permissions in Redis volumes
docker run --rm -v "${currentdir}_openc3-redis-v:/original" --user root docker.io/openc3inc/openc3-operator:5.13.0 sh -c "chown -R $userid /original"
docker run --rm -v "${currentdir}_openc3-redis-ephemeral-v:/original" --user root docker.io/openc3inc/openc3-operator:5.13.0 sh -c "chown -R $userid /original"

# Adjust file permissions in Minio bucket volume
docker run --rm -v "${currentdir}_openc3-bucket-v:/original" --user root docker.io/openc3inc/openc3-operator:5.13.0 sh -c "chown -R $userid:$userid /original"

# Handle rename of postgres volume
docker volume create --label "com.docker.compose.project"="${currentdir}" --label "com.docker.compose.version"="2.23.0" --label "com.docker.compose.volume"="openc3-postgresql-v" "${currentdir}_openc3-postgresql-v"
docker run --rm -v "${currentdir}_openc3-postgresql:/original" -v "${currentdir}_openc3-postgresql-v:/new" --user root docker.io/openc3inc/openc3-operator:5.13.0 sh -c "cp -Rp /original/* /new/ && chown 70:70 /new"

# All Done! - At this point you should be able to startup successfully with ./openc3.sh run
# Check "docker ps" to make sure none of your containers are restarting. If so, please reach out to support@openc3.com
# You also may want to delete the old postgres volume if everything was successful
