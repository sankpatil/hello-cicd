
pipeline {
    agent any

    environment {
        IMAGE_NAME = 'hello-cicd'
        CONTAINER_NAME = 'hello-cicd-container'

        DOCKER_EXE = 'C:\\Users\\Sanket\\AppData\\Local\\Programs\\DockerDesktop\\resources\\bin\\docker.exe'
    }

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

                    "%DOCKER_EXE%" build -t %IMAGE_NAME%:%BUILD_NUMBER% .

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

                Write-Host "Docker Username: $env:DOCKER_USERNAME"

                # Use a separate Docker configuration
                $env:DOCKER_CONFIG = "$env:TEMP\\jenkins-docker-$env:BUILD_NUMBER"

                New-Item -ItemType Directory -Force -Path $env:DOCKER_CONFIG | Out-Null

                try {
                    # Docker Hub Login using PowerShell native pipeline
                    $env:DOCKER_PASSWORD.Trim() | & $env:DOCKER_EXE login -u $env:DOCKER_USERNAME --password-stdin

                    if ($LASTEXITCODE -ne 0) {
                        throw "Docker Hub Login Failed"
                    }

                    Write-Host "Docker Hub Login Successful"

                    # Tag image
                    $localImage = "$($env:IMAGE_NAME):$($env:BUILD_NUMBER)"
                    $remoteImage = "$($env:DOCKER_USERNAME)/$($env:IMAGE_NAME):$($env:BUILD_NUMBER)"

                    & $env:DOCKER_EXE tag $localImage $remoteImage

                    if ($LASTEXITCODE -ne 0) {
                        throw "Docker Image Tag Failed"
                    }

                    # Push image
                    & $env:DOCKER_EXE push $remoteImage

                    if ($LASTEXITCODE -ne 0) {
                        throw "Docker Image Push Failed"
                    }

                    Write-Host "Docker Image Push Successful"
                }
                finally {
                    & $env:DOCKER_EXE logout 2>$null

                    Remove-Item -Recurse -Force $env:DOCKER_CONFIG -ErrorAction SilentlyContinue
                }
            '''
                }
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

                $env:DOCKER_CONFIG = "$env:TEMP\\jenkins-docker-$env:BUILD_NUMBER"
                $passwordFile = "$env:TEMP\\docker-password-$env:BUILD_NUMBER.txt"

                New-Item -ItemType Directory -Force -Path $env:DOCKER_CONFIG | Out-Null

                try {
                    # Write PAT as ASCII without BOM
                    [System.IO.File]::WriteAllText(
                        $passwordFile,
                        $env:DOCKER_PASSWORD.Trim(),
                        [System.Text.Encoding]::ASCII
                    )

                    # Docker Hub Login using file redirection
                    $command = '""{0}" login -u "{1}" --password-stdin < "{2}""' -f `
                        $env:DOCKER_EXE, $env:DOCKER_USERNAME, $passwordFile

                    & cmd.exe /c $command

                    if ($LASTEXITCODE -ne 0) {
                        throw "Docker Hub Login Failed"
                    }

                    Write-Host "Docker Hub Login Successful"

                    # Tag image
                    $localImage = "$($env:IMAGE_NAME):$($env:BUILD_NUMBER)"
                    $remoteImage = "$($env:DOCKER_USERNAME)/$($env:IMAGE_NAME):$($env:BUILD_NUMBER)"

                    & $env:DOCKER_EXE tag $localImage $remoteImage

                    if ($LASTEXITCODE -ne 0) {
                        throw "Docker Tag Failed"
                    }

                    # Push image
                    & $env:DOCKER_EXE push $remoteImage

                    if ($LASTEXITCODE -ne 0) {
                        throw "Docker Push Failed"
                    }

                    Write-Host "Docker Image Push Successful"
                }
                finally {
                    Remove-Item $passwordFile -Force -ErrorAction SilentlyContinue

                    & $env:DOCKER_EXE logout 2>$null

                    Remove-Item $env:DOCKER_CONFIG -Recurse -Force -ErrorAction SilentlyContinue
                }
            '''
                }
            }
        }


        stage('Docker Deploy') {
            steps {
                bat '''
                    @echo off

                    "%DOCKER_EXE%" stop %CONTAINER_NAME% >NUL 2>&1

                    "%DOCKER_EXE%" rm %CONTAINER_NAME% >NUL 2>&1

                    "%DOCKER_EXE%" run -d --name %CONTAINER_NAME% -p 8082:8080 %IMAGE_NAME%:%BUILD_NUMBER%

                    if errorlevel 1 exit /b 1
                '''
            }
        }
    }

    post {
        always {
            bat '''
                @echo off

                "%DOCKER_EXE%" image prune -f >NUL 2>&1

                exit /b 0
            '''
        }
    }
}
