@echo off

if "%1" == "" (
  GOTO usage
)
if "%1" == "encode" (
  GOTO encode
)
if "%1" == "hash" (
  GOTO hash
)
if "%1" == "pull" (
  GOTO pull
)
if "%1" == "save" (
  GOTO save
)
if "%1" == "load" (
  GOTO load
)
if "%1" == "tag" (
  GOTO tag
)
if "%1" == "push" (
  GOTO push
)
if "%1" == "zip" (
  GOTO zip
)
if "%1" == "clean" (
  GOTO clean
)
if "%1" == "hostsetup" (
  GOTO hostsetup
)
if "%1" == "hostenter" (
  GOTO hostenter
)

GOTO usage

:encode
  powershell -c "[Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes("""%2"""))"
GOTO :EOF

:hash
  powershell -c "new-object System.Security.Cryptography.SHA256Managed | ForEach-Object {$_.ComputeHash([System.Text.Encoding]::UTF8.GetBytes("""%2"""))} | ForEach-Object {$_.ToString("""x2""")} | Write-Host -NoNewline"
GOTO :EOF

:pull
  if "%2" == "" (
    @echo "Usage: pull <TAG> [REPO] [NAMESPACE]" 1>&2
    @echo "e.g. pull 5.1.0" 1>&2
    @echo "e.g. pull 5.1.0 ghcr.io openc3" 1>&2
    GOTO :EOF
  )
  set tag=%~2
  if "%3" == "" (
    set repo=ghcr.io
  ) else (
    set repo=%~3
  )
  if "%4" == "" (
    set namespace=openc3
  ) else (
    set namespace=%~4
  )

  echo on
  docker pull !repo!/!namespace!/openc3-cosmos-enterprise-cmd-tlm-api:!tag! || exit /b
  docker pull !repo!/!namespace!/openc3-cosmos-enterprise-init:!tag! || exit /b
  docker pull !repo!/!namespace!/openc3-cosmos-enterprise-script-runner-api:!tag! || exit /b
  docker pull !repo!/!namespace!/openc3-enterprise-buckets:!tag! || exit /b
  docker pull !repo!/!namespace!/openc3-enterprise-gem:!tag! || exit /b
  docker pull !repo!/!namespace!/openc3-enterprise-grafana:!tag! || exit /b
  docker pull !repo!/!namespace!/openc3-enterprise-keycloak:!tag! || exit /b
  docker pull !repo!/!namespace!/openc3-enterprise-metrics:!tag! || exit /b
  docker pull !repo!/!namespace!/openc3-enterprise-nfs:!tag! || exit /b
  docker pull !repo!/!namespace!/openc3-enterprise-operator:!tag! || exit /b
  docker pull !repo!/!namespace!/openc3-enterprise-postgresql:!tag! || exit /b
  docker pull !repo!/!namespace!/openc3-enterprise-redis:!tag! || exit /b
  docker pull !repo!/!namespace!/openc3-enterprise-traefik:!tag! || exit /b
  docker pull !repo!/!namespace!/openc3-enterprise-tsdb:!tag! || exit /b
  echo off
GOTO :EOF

:save
  if "%5" == "" (
    set repo=%~2
    set namespace=%~3
    set tag=%~4
    if not exist tmp md tmp

    echo on
    docker pull !repo!/!namespace!/openc3-cosmos-enterprise-cmd-tlm-api:!tag! || exit /b
    docker pull !repo!/!namespace!/openc3-cosmos-enterprise-init:!tag! || exit /b
    docker pull !repo!/!namespace!/openc3-cosmos-enterprise-script-runner-api:!tag! || exit /b
    docker pull !repo!/!namespace!/openc3-enterprise-buckets:!tag! || exit /b
    docker pull !repo!/!namespace!/openc3-enterprise-gem:!tag! || exit /b
    docker pull !repo!/!namespace!/openc3-enterprise-grafana:!tag! || exit /b
    docker pull !repo!/!namespace!/openc3-enterprise-keycloak:!tag! || exit /b
    docker pull !repo!/!namespace!/openc3-enterprise-metrics:!tag! || exit /b
    docker pull !repo!/!namespace!/openc3-enterprise-nfs:!tag! || exit /b
    docker pull !repo!/!namespace!/openc3-enterprise-operator:!tag! || exit /b
    docker pull !repo!/!namespace!/openc3-enterprise-postgresql:!tag! || exit /b
    docker pull !repo!/!namespace!/openc3-enterprise-redis:!tag! || exit /b
    docker pull !repo!/!namespace!/openc3-enterprise-traefik:!tag! || exit /b
    docker pull !repo!/!namespace!/openc3-enterprise-tsdb:!tag! || exit /b

    docker save !repo!/!namespace!/openc3-cosmos-enterprise-cmd-tlm-api:!tag! -o tmp/openc3-cosmos-enterprise-cmd-tlm-api-!tag!.tar || exit /b
    docker save !repo!/!namespace!/openc3-cosmos-enterprise-init:!tag! -o tmp/openc3-cosmos-enterprise-init-!tag!.tar || exit /b
    docker save !repo!/!namespace!/openc3-cosmos-enterprise-script-runner-api:!tag! -o tmp/openc3-cosmos-enterprise-script-runner-api-!tag!.tar || exit /b
    docker save !repo!/!namespace!/openc3-enterprise-buckets:!tag! -o tmp/openc3-enterprise-buckets-!tag!.tar || exit /b
    docker save !repo!/!namespace!/openc3-enterprise-gem:!tag! -o tmp/openc3-enterprise-gem-!tag!.tar || exit /b
    docker save !repo!/!namespace!/openc3-enterprise-grafana:!tag! -o tmp/openc3-enterprise-grafana-!tag!.tar || exit /b
    docker save !repo!/!namespace!/openc3-enterprise-keycloak:!tag! -o tmp/openc3-enterprise-keycloak-!tag!.tar || exit /b
    docker save !repo!/!namespace!/openc3-enterprise-metrics:!tag! -o tmp/openc3-enterprise-metrics-!tag!.tar || exit /b
    docker save !repo!/!namespace!/openc3-enterprise-nfs:!tag! -o tmp/openc3-enterprise-nfs-!tag!.tar || exit /b
    docker save !repo!/!namespace!/openc3-enterprise-operator:!tag! -o tmp/openc3-enterprise-operator-!tag!.tar || exit /b
    docker save !repo!/!namespace!/openc3-enterprise-postgresql:!tag! -o tmp/openc3-enterprise-postgresql-!tag!.tar || exit /b
    docker save !repo!/!namespace!/openc3-enterprise-redis:!tag! -o tmp/openc3-enterprise-redis-!tag!.tar || exit /b
    docker save !repo!/!namespace!/openc3-enterprise-traefik:!tag! -o tmp/openc3-enterprise-traefik-!tag!.tar || exit /b
    docker save !repo!/!namespace!/openc3-enterprise-tsdb:!tag! -o tmp/openc3-enterprise-tsdb-!tag!.tar || exit /b
    echo off
  ) else (
    @echo "Usage: save <REPO> <NAMESPACE> <TAG>" 1>&2
    @echo "e.g. save ghcr.io openc3 5.1.0" 1>&2
  )
GOTO :EOF

:load
  if "%2" == "" (
    set tag=latest
  ) else (
    set tag=%~2
  )
  echo on
  docker load -i tmp/openc3-cosmos-enterprise-cmd-tlm-api-!tag!.tar || exit /b
  docker load -i tmp/openc3-cosmos-enterprise-init-!tag!.tar || exit /b
  docker load -i tmp/openc3-cosmos-enterprise-script-runner-api-!tag!.tar || exit /b
  docker load -i tmp/openc3-enterprise-buckets-!tag!.tar || exit /b
  docker load -i tmp/openc3-enterprise-gem-!tag!.tar || exit /b
  docker load -i tmp/openc3-enterprise-grafana-!tag!.tar || exit /b
  docker load -i tmp/openc3-enterprise-keycloak-!tag!.tar || exit /b
  docker load -i tmp/openc3-enterprise-metrics-!tag!.tar || exit /b
  docker load -i tmp/openc3-enterprise-nfs-!tag!.tar || exit /b
  docker load -i tmp/openc3-enterprise-operator-!tag!.tar || exit /b
  docker load -i tmp/openc3-enterprise-postgresql-!tag!.tar || exit /b
  docker load -i tmp/openc3-enterprise-redis-!tag!.tar || exit /b
  docker load -i tmp/openc3-enterprise-traefik-!tag!.tar || exit /b
  docker load -i tmp/openc3-enterprise-tsdb-!tag!.tar || exit /b
  echo off
GOTO :EOF

:tag
  if "%5" == "" (
    @echo "Usage: tag <REPO1> <REPO2> <NAMESPACE1> <TAG1> <NAMESPACE2> <TAG2>" 1>&2
    @echo "e.g. tag ghcr.io localhost:12345 openc3 latest" 1>&2
    @echo "Note: NAMESPACE2 and TAG2 default to NAMESPACE1 and TAG1 if not given" 1>&2
    GOTO :EOF
  )

  set repo1=%~2
  set repo2=%~3
  set namespace1=%~4
  set tag1=%~5
  if "%6" == "" (
    set namespace2=!namespace1!
  ) else (
    set namespace2=%~6
  )
  if "%7" == "" (
    set tag2=!tag1!
  ) else (
    set tag2=%~7
  )

  echo on
  docker tag !repo1!/!namespace1!/openc3-cosmos-enterprise-cmd-tlm-api:!tag1! !repo2!/!namespace2!/openc3-cosmos-enterprise-cmd-tlm-api:!tag2!
  docker tag !repo1!/!namespace1!/openc3-cosmos-enterprise-init:!tag1! !repo2!/!namespace2!/openc3-cosmos-enterprise-init:!tag2!
  docker tag !repo1!/!namespace1!/openc3-cosmos-enterprise-script-runner-api:!tag1! !repo2!/!namespace2!/openc3-cosmos-enterprise-script-runner-api:!tag2!
  docker tag !repo1!/!namespace1!/openc3-enterprise-buckets:!tag1! !repo2!/!namespace2!/openc3-enterprise-buckets:!tag2!
  docker tag !repo1!/!namespace1!/openc3-enterprise-gem:!tag1! !repo2!/!namespace2!/openc3-enterprise-gem:!tag2!
  docker tag !repo1!/!namespace1!/openc3-enterprise-grafana:!tag1! !repo2!/!namespace2!/openc3-enterprise-grafana:!tag2!
  docker tag !repo1!/!namespace1!/openc3-enterprise-keycloak:!tag1! !repo2!/!namespace2!/openc3-enterprise-keycloak:!tag2!
  docker tag !repo1!/!namespace1!/openc3-enterprise-metrics:!tag1! !repo2!/!namespace2!/openc3-enterprise-metrics:!tag2!
  docker tag !repo1!/!namespace1!/openc3-enterprise-nfs:!tag1! !repo2!/!namespace2!/openc3-enterprise-nfs:!tag2!
  docker tag !repo1!/!namespace1!/openc3-enterprise-operator:!tag1! !repo2!/!namespace2!/openc3-enterprise-operator:!tag2!
  docker tag !repo1!/!namespace1!/openc3-enterprise-postgresql:!tag1! !repo2!/!namespace2!/openc3-enterprise-postgresql:!tag2!
  docker tag !repo1!/!namespace1!/openc3-enterprise-redis:!tag1! !repo2!/!namespace2!/openc3-enterprise-redis:!tag2!
  docker tag !repo1!/!namespace1!/openc3-enterprise-traefik:!tag1! !repo2!/!namespace2!/openc3-enterprise-traefik:!tag2!
  docker tag !repo1!/!namespace1!/openc3-enterprise-tsdb:!tag1! !repo2!/!namespace2!/openc3-enterprise-tsdb:!tag2!
  echo off
GOTO :EOF

:push
  if "%5" == "" (
    set repo=%~2
    set namespace=%~3
    set tag=%~4
    if not exist tmp md tmp

    echo on
    docker push !repo!/!namespace!/openc3-cosmos-enterprise-cmd-tlm-api:!tag!
    docker push !repo!/!namespace!/openc3-cosmos-enterprise-init:!tag!
    docker push !repo!/!namespace!/openc3-cosmos-enterprise-script-runner-api:!tag!
    docker push !repo!/!namespace!/openc3-enterprise-buckets:!tag!
    docker push !repo!/!namespace!/openc3-enterprise-gem:!tag!
    docker push !repo!/!namespace!/openc3-enterprise-grafana:!tag!
    docker push !repo!/!namespace!/openc3-enterprise-keycloak:!tag!
    docker push !repo!/!namespace!/openc3-enterprise-metrics:!tag!
    docker push !repo!/!namespace!/openc3-enterprise-nfs:!tag!
    docker push !repo!/!namespace!/openc3-enterprise-operator:!tag!
    docker push !repo!/!namespace!/openc3-enterprise-postgresql:!tag!
    docker push !repo!/!namespace!/openc3-enterprise-redis:!tag!
    docker push !repo!/!namespace!/openc3-enterprise-traefik:!tag!
    docker push !repo!/!namespace!/openc3-enterprise-tsdb:!tag!
    echo off
  ) else (
    @echo "Usage: push <REPO> <NAMESPACE> <TAG>" 1>&2
    @echo "e.g. push localhost:12345 openc3 latest" 1>&2
  )
GOTO :EOF

:zip
  zip -r openc3.zip *.* -x "*.git*" -x "*coverage*" -x "*tmp/cache*" -x "*node_modules*"
GOTO :EOF

:clean
  for /d /r %%i in (*node_modules*) do (
    echo Removing "%%i"
    @rmdir /s /q "%%i"
  )
  for /d /r %%i in (*coverage*) do (
    echo Removing "%%i"
    @rmdir /s /q "%%i"
  )
  REM Prompt for removing pnpm-lock.yaml files
  forfiles /S /M pnpm-lock.yaml /C "cmd /c del /P @path"
  REM Prompt for removing Gemfile.lock files
  forfiles /S /M Gemfile.lock /C "cmd /c del /P @path"
GOTO :EOF

:hostsetup
  if "%5" == "" (
    set repo=%~2
    set namespace=%~3
    set tag=%~4

    echo on
    docker run --rm --privileged --pid=host --entrypoint='' --user root !repo!/!namespace!/openc3-enterprise-operator:!tag! nsenter -t 1 -m -u -n -i -- sh -c "echo never > /sys/kernel/mm/transparent_hugepage/enabled" || exit /b
    docker run --rm --privileged --pid=host --entrypoint='' --user root !repo!/!namespace!/openc3-enterprise-operator:!tag! nsenter -t 1 -m -u -n -i -- sh -c "echo never > /sys/kernel/mm/transparent_hugepage/defrag" || exit /b
    docker run --rm --privileged --pid=host --entrypoint='' --user root !repo!/!namespace!/openc3-enterprise-operator:!tag! nsenter -t 1 -m -u -n -i -- sh -c "sysctl -w vm.max_map_count=262144" || exit /b
    echo off
  ) else (
    @echo "Usage: hostsetup <REPO> <NAMESPACE> <TAG>" 1>&2
    @echo "e.g. hostsetup ghcr.io openc3 latest" 1>&2
  )
GOTO :EOF

:hostenter
  docker run -it --rm --privileged --pid=host !OPENC3_DEPENDENCY_REGISTRY!/alpine:!ALPINE_VERSION!.!ALPINE_BUILD! nsenter -t 1 -m -u -n -i sh
GOTO :EOF

:usage
  @echo Usage: %1 [encode, hash, save, load, tag, push, pull, zip, clean, hostsetup] 1>&2
  @echo *  encode: encode a string to base64 1>&2
  @echo *  hash: hash a string using SHA-256 1>&2
  @echo *  save: save openc3 to tar files 1>&2
  @echo *  load: load openc3 tar files 1>&2
  @echo *  tag: tag images 1>&2
  @echo *  push: push images 1>&2
  @echo *  pull: pull images from a registry 1>&2
  @echo *  zip: create openc3 zipfile 1>&2
  @echo *  clean: remove node_modules, coverage, etc 1>&2
  @echo *  hostsetup: configure host for redis 1>&2
  @echo *  hostenter: sh into vm host 1>&2

@echo on
