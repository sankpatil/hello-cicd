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
                    powershell '''
                        $ErrorActionPreference = "Stop"
                        $docker = "C:\\Users\\Sanket\\AppData\\Local\\Programs\\DockerDesktop\\resources\\bin\\docker.exe"

                        Write-Output "Logging in as: $env:DOCKER_USERNAME"
                        [System.Text.Encoding]::UTF8.GetBytes($env:DOCKER_PASSWORD + "`n") | & $docker login -u $env:DOCKER_USERNAME --password-stdin
                        if ($LASTEXITCODE -ne 0) {
                            throw "Docker Hub login failed"
                        }

                        & $docker tag "hello-cicd:$env:BUILD_NUMBER" "$env:DOCKER_USERNAME/hello-cicd:$env:BUILD_NUMBER"
                        if ($LASTEXITCODE -ne 0) {
                            throw "Docker tag failed"
                        }

                        & $docker push "$env:DOCKER_USERNAME/hello-cicd:$env:BUILD_NUMBER"
                        if ($LASTEXITCODE -ne 0) {
                            throw "Docker push failed"
                        }

                        & $docker logout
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