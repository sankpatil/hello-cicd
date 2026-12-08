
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

                        $env:DOCKER_CONFIG = "$env:TEMP\\jenkins-docker-$env:BUILD_NUMBER"
                        New-Item -ItemType Directory -Force -Path $env:DOCKER_CONFIG | Out-Null

                        try {
                            $process = New-Object System.Diagnostics.Process
                            $process.StartInfo.FileName = $env:DOCKER_EXE
                            $process.StartInfo.Arguments = "login -u $env:DOCKER_USERNAME --password-stdin"
                            $process.StartInfo.UseShellExecute = $false
                            $process.StartInfo.RedirectStandardInput = $true
                            $process.StartInfo.RedirectStandardOutput = $true
                            $process.StartInfo.RedirectStandardError = $true
                            $process.StartInfo.CreateNoWindow = $true

                            $process.Start() | Out-Null

                            $bytes = [System.Text.Encoding]::UTF8.GetBytes($env:DOCKER_PASSWORD + "`n")
                            $process.StandardInput.BaseStream.Write($bytes, 0, $bytes.Length)
                            $process.StandardInput.Close()

                            $stdout = $process.StandardOutput.ReadToEnd()
                            $stderr = $process.StandardError.ReadToEnd()
                            $process.WaitForExit()

                            Write-Output $stdout

                            if ($process.ExitCode -ne 0) {
                                throw "Docker Hub login failed: $stderr"
                            }

                            & $env:DOCKER_EXE tag "$env:IMAGE_NAME:$env:BUILD_NUMBER" "$env:DOCKER_USERNAME/$env:IMAGE_NAME:$env:BUILD_NUMBER"
                            if ($LASTEXITCODE -ne 0) {
                                throw "Docker image tagging failed"
                            }

                            & $env:DOCKER_EXE push "$env:DOCKER_USERNAME/$env:IMAGE_NAME:$env:BUILD_NUMBER"
                            if ($LASTEXITCODE -ne 0) {
                                throw "Docker image push failed"
                            }
                        }
                        finally {
                            & $env:DOCKER_EXE logout 2>$null
                            Remove-Item -Recurse -Force $env:DOCKER_CONFIG -ErrorAction SilentlyContinue
                        }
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

                        "%DOCKER_EXE%" stop %CONTAINER_NAME% >NUL 2>&1
                        "%DOCKER_EXE%" rm %CONTAINER_NAME% >NUL 2>&1

                        "%DOCKER_EXE%" run -d --name %CONTAINER_NAME% -p 8082:8080 %DOCKER_USERNAME%/%IMAGE_NAME%:%BUILD_NUMBER%

                        if errorlevel 1 exit /b 1
                    '''
                }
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
