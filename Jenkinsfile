pipeline {
  agent none

  options {
    disableConcurrentBuilds()
    buildDiscarder(logRotator(numToKeepStr: '30'))
  }

  environment {
    REGISTRY = 'registry.internal:5000'
    IMAGE = 'registry.internal:5000/anki-sync-server'
  }

  stages {
    stage('betterleaks') {
      agent { label 'betterleaks' }
      steps {
        withChecks('betterleaks') {
          sh 'betterleaks git . --redact --no-banner --verbose'
        }
      }
    }

    stage('build-push') {
      when {
        anyOf {
          branch 'dev'
          branch 'main'
        }
      }
      agent { label 'dind' }
      steps {
        withChecks('build-push') {
          withCredentials([
            usernamePassword(
              credentialsId: 'registry-creds',
              usernameVariable: 'REGISTRY_USER',
              passwordVariable: 'REGISTRY_PASSWORD'
            )
          ]) {
            sh '''
              set -euo pipefail

              ANKI_VERSION="$(cat VERSION)"
              SHA="$(git rev-parse --short=12 HEAD)"

              printf '%s' "$REGISTRY_PASSWORD" |
                docker login "$REGISTRY" -u "$REGISTRY_USER" --password-stdin

              docker build \
                --build-arg ANKI_VERSION="$ANKI_VERSION" \
                -t "$IMAGE:$ANKI_VERSION" \
                -t "$IMAGE:$SHA" .

              docker push "$IMAGE:$ANKI_VERSION"
              docker push "$IMAGE:$SHA"
            '''
          }
        }
      }
    }
  }
}
