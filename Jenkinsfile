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

        stage('Docker Build') {
            steps {
                bat '''
                    @echo off
                    set DOCKER_EXE="C:\\Users\\Sanket\\AppData\\Local\\Programs\\DockerDesktop\\resources\\bin\\docker.exe"
                    %DOCKER_EXE% build -t hello-cicd:%BUILD_NUMBER% .
                    if errorlevel 1 exit /b 1
                '''
            }
        }

        stage('Docker Push') {
            steps {
                withCredentials([usernamePassword(
                    credentialsId: 'dockerhub-credentials',
                    usernameVariable: 'DOCKER_USERNAME',
                    passwordVariable: 'DOCKER_PASSWORD'
                )]) {
                    bat '''
                        @echo off
                        set DOCKER_EXE="C:\\Users\\Sanket\\AppData\\Local\\Programs\\DockerDesktop\\resources\\bin\\docker.exe"

                        echo Testing login for %DOCKER_USERNAME%...
                        <nul set /p =%DOCKER_PASSWORD%| %DOCKER_EXE% login -u %DOCKER_USERNAME% --password-stdin
                        if errorlevel 1 exit /b 1

                        %DOCKER_EXE% tag hello-cicd:%BUILD_NUMBER% %DOCKER_USERNAME%/hello-cicd:%BUILD_NUMBER%
                        if errorlevel 1 exit /b 1

                        %DOCKER_EXE% push %DOCKER_USERNAME%/hello-cicd:%BUILD_NUMBER%
                        if errorlevel 1 exit /b 1

                        %DOCKER_EXE% logout
                    '''
                }
            }
        }

        stage('Docker Deploy') {
            steps {
                withCredentials([usernamePassword(
                    credentialsId: 'dockerhub-credentials',
                    usernameVariable: 'DOCKER_USERNAME',
                    passwordVariable: 'DOCKER_PASSWORD'
                )]) {
                    bat '''
                        @echo off
                        set DOCKER_EXE="C:\\Users\\Sanket\\AppData\\Local\\Programs\\DockerDesktop\\resources\\bin\\docker.exe"

                        %DOCKER_EXE% stop hello-cicd-container 2>NUL
                        %DOCKER_EXE% rm hello-cicd-container 2>NUL
                        %DOCKER_EXE% run -d --name hello-cicd-container -p 8082:8080 %DOCKER_USERNAME%/hello-cicd:%BUILD_NUMBER%
                        if errorlevel 1 exit /b 1
                    '''
                }
            }
        }

    }
}