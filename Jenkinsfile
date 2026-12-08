
pipeline {
    agent any

    options {
        skipDefaultCheckout(true)
    }

    environment {
        IMAGE_NAME = 'hello-cicd'
        DOCKER_USERNAME = 'sanketpatil2026'
        CONTAINER_NAME = 'hello-cicd-container'

        DOCKER_EXE = 'C:\\Users\\Sanket\\AppData\\Local\\Programs\\DockerDesktop\\resources\\bin\\docker.exe'
    }

    stages {

        // 1. Checkout Source Code
        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        // 2. Maven Build
        stage('Build') {
            steps {
                bat 'mvn clean package'
            }
        }

        // 3. Archive JAR
        stage('Archive') {
            steps {
                archiveArtifacts(
                        artifacts: 'target/*.jar',
                        fingerprint: true
                )
            }
        }

        // 4. Docker Build and Push
        stage('Docker Build & Push') {
            steps {
                script {
                    def imageTag = "${env.DOCKER_USERNAME}/${env.IMAGE_NAME}:${env.BUILD_NUMBER}"

                    withEnv([
                            'PATH+DOCKER=C:/Users/Sanket/AppData/Local/Programs/DockerDesktop/resources/bin'
                    ]) {

                        docker.withRegistry(
                                'https://index.docker.io/v1/',
                                'dockerhub-credentials'
                        ) {

                            // Build Docker Image
                            def appImage = docker.build(imageTag)

                            echo "Docker Image Build Successful: ${imageTag}"

                            // Push Docker Image
                            appImage.push()

                            echo "Docker Image Push Successful: ${imageTag}"
                        }
                    }
                }
            }
        }

        // 5. Docker Deploy
        stage('Docker Deploy') {
            steps {
                bat '''
                    @echo off

                    echo Stopping Previous Container...

                    "%DOCKER_EXE%" rm -f %CONTAINER_NAME% >NUL 2>&1

                    echo Starting New Container...

                    "%DOCKER_EXE%" run -d ^
                        --name %CONTAINER_NAME% ^
                        -p 8082:8080 ^
                        %DOCKER_USERNAME%/%IMAGE_NAME%:%BUILD_NUMBER%

                    if errorlevel 1 exit /b 1

                    echo Docker Deployment Successful
                '''
            }
        }
    }

    post {
        success {
            echo 'CI/CD Pipeline Completed Successfully!'
            echo 'Application URL: http://localhost:8082'
        }

        failure {
            echo 'CI/CD Pipeline Failed. Check Console Output.'
        }

        always {
            echo 'Pipeline Execution Finished.'
        }
    }
}
