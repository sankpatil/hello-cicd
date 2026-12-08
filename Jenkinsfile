
pipeline {
    agent any

    options {
        skipDefaultCheckout(true)
    }

    environment {
        IMAGE_NAME = 'hello-cicd'
        CONTAINER_NAME = 'hello-cicd-container'

        DOCKER_EXE = 'C:\\Users\\Sanket\\AppData\\Local\\Programs\\DockerDesktop\\resources\\bin\\docker.exe'
    }

    stages {

        // 1. Checkout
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
                archiveArtifacts artifacts: 'target/*.jar', fingerprint: true
            }
        }

        // 4. Docker Build
        stage('Docker Build') {
            steps {
                bat '''
                    "%DOCKER_EXE%" build -t %IMAGE_NAME%:%BUILD_NUMBER% .
                    if errorlevel 1 exit /b 1
                '''
            }
        }

        // 5. Docker Hub Login + Push
        stage('Docker Push') {
            steps {
                withCredentials([usernamePassword(
                        credentialsId: 'dockerhub-credentials',
                        usernameVariable: 'DOCKER_USERNAME',
                        passwordVariable: 'DOCKER_PASSWORD'
                )]) {
                    powershell '''
                        $ErrorActionPreference = "Continue"

                        $env:DOCKER_CONFIG = "$env:TEMP\\jenkins-docker-$env:BUILD_NUMBER"
                        $passwordFile = "$env:TEMP\\docker-password-$env:BUILD_NUMBER.txt"

                        New-Item -ItemType Directory -Force -Path $env:DOCKER_CONFIG | Out-Null

                        try {
                            # Save Docker Hub PAT as ASCII without BOM
                            [System.IO.File]::WriteAllText(
                                $passwordFile,
                                $env:DOCKER_PASSWORD.Trim(),
                                [System.Text.Encoding]::ASCII
                            )

                            Write-Host "Docker Username: $env:DOCKER_USERNAME"
                            Write-Host "Starting Docker Hub Login..."

                            # Login using CMD input redirection
                            $command = '"' + $env:DOCKER_EXE + '" login -u "' + $env:DOCKER_USERNAME + '" --password-stdin < "' + $passwordFile + '"'

                            & $env:ComSpec /c $command
                            $loginExitCode = $LASTEXITCODE

                            if ($loginExitCode -ne 0) {
                                throw "Docker Hub Login Failed. Exit Code: $loginExitCode"
                            }

                            Write-Host "Docker Hub Login Successful"

                            # Tag Docker image
                            $localImage = "$($env:IMAGE_NAME):$($env:BUILD_NUMBER)"
                            $remoteImage = "$($env:DOCKER_USERNAME)/$($env:IMAGE_NAME):$($env:BUILD_NUMBER)"

                            & $env:DOCKER_EXE tag $localImage $remoteImage
                            if ($LASTEXITCODE -ne 0) {
                                throw "Docker Image Tag Failed"
                            }

                            Write-Host "Docker Image Tagged Successfully"

                            # Push Docker image
                            & $env:DOCKER_EXE push $remoteImage
                            if ($LASTEXITCODE -ne 0) {
                                throw "Docker Image Push Failed"
                            }

                            Write-Host "Docker Image Push Successful"
                        }
                        finally {
                            # Remove temporary password file
                            Remove-Item $passwordFile -Force -ErrorAction SilentlyContinue

                            # Logout from Docker Hub
                            & $env:DOCKER_EXE logout 2>$null

                            # Remove temporary Docker config
                            Remove-Item $env:DOCKER_CONFIG -Recurse -Force -ErrorAction SilentlyContinue
                        }
                    '''
                }
            }
        }

        // 6. Docker Deploy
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
