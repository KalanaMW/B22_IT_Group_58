// Runs the merged regression suite against the dedicated Team 58 QA stack on Oracle A1.
pipeline {
  agent { label 'team58-cypress' }

  options {
    disableConcurrentBuilds()
    skipDefaultCheckout()
    timeout(time: 25, unit: 'MINUTES')
    buildDiscarder(logRotator(numToKeepStr: '10'))
  }

  environment {
    CI = 'true'
    NO_COLOR = '1'
  }

  stages {
    stage('Prepare workspace') {
      steps {
        dir('reports') {
          deleteDir()
        }
        checkout scm
      }
    }
    stage('Check QA environment') {
      steps {
        sh '''
          set +x
          set -eu
          test "$BASE_URL" = 'http://team58-qa-app:8080'
          test "$DB_HOST" = 'team58-qa-db'
          test "$DB_NAME" = 'team58_qa_ci'
          test -n "$DB_USER"
          test -n "$DB_PASSWORD"
          node --version
          curl --fail --silent --show-error --max-time 10 "$BASE_URL/api/health"
        '''
      }
    }
    stage('Install') {
      steps {
        sh 'npm ci --no-audit --no-fund'
      }
    }
    stage('API and UI regression tests') {
      steps {
        sh 'npm run ci:regression'
      }
    }
  }

  post {
    always {
      junit testResults: 'reports/junit/team58-pilot-*.xml,reports/junit/regression-*.xml',
            allowEmptyResults: currentBuild.currentResult != 'SUCCESS'
    }
    cleanup {
      archiveArtifacts artifacts: 'reports/**', allowEmptyArchive: true
    }
  }
}
