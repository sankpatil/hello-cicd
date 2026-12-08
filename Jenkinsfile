
pipeline {
    agent any

    stages {

        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Build') {
            steps {
                bat 'mvn clean package'
            }
        }

        stage('Archive') {
            steps {
                archiveArtifacts artifacts: 'target/*.jar', fingerprint: true
            }
        }



stage('Deploy') {
    steps {
        bat '''
            if not exist "C:\\CI-CD\\deployment" mkdir "C:\\CI-CD\\deployment"

            copy /Y "target\\hello-cicd-0.0.1-SNAPSHOT.jar" "C:\\CI-CD\\deployment\\hello-cicd-0.0.1-SNAPSHOT.jar"
        '''

        withEnv(['JENKINS_NODE_COOKIE=dontKillMe']) {
            bat '''
                powershell -NoProfile -ExecutionPolicy Bypass -File "deploy.ps1"
            '''
        }
    }
}

    }
}
