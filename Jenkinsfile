// Runs the automated tests on a Windows Jenkins machine.
// The QA Training App and MySQL must already be running on the same machine.
pipeline {
  agent any

  options {
    timeout(time: 60, unit: 'MINUTES')
    disableConcurrentBuilds() // all tests share one database
  }

  environment {
    BASE_URL = 'http://localhost:8080'
    NO_COLOR = '1'
  }

  stages {
    stage('Install') {
      steps {
        bat 'if exist reports rmdir /s /q reports'
        bat 'npm ci --no-audit --no-fund'
      }
    }

    stage('Check the app is running') {
      steps {
        bat 'curl --fail --silent --show-error --output NUL %BASE_URL%/admin/login'
      }
    }

    // A failure here is a new problem, so it fails the build.
    stage('Regression tests') {
      steps {
        bat 'npm run ci:regression'
      }
    }

    // These tests fail because of bugs already reported in Task 3.
    // The stage is marked unstable, but the build is not blocked.
    stage('Known bugs') {
      steps {
        catchError(buildResult: 'SUCCESS', stageResult: 'UNSTABLE') {
          bat 'npm run ci:known-bugs'
        }
      }
    }
  }

  post {
    always {
      junit testResults: 'reports/junit/regression-*.xml', allowEmptyResults: true
      archiveArtifacts artifacts: 'reports/**', allowEmptyArchive: true
    }
  }
}
