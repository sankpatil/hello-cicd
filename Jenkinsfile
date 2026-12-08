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
                    "C:\\Users\\Sanket\\AppData\\Local\\Programs\\DockerDesktop\\resources\\bin\\docker.exe" build -t hello-cicd:%BUILD_NUMBER% .
                '''
            }
        }

//        stage('Docker Push') {
//            steps {
//                withCredentials([usernamePassword(
//                    credentialsId: 'dockerhub-credentials',
//                    usernameVariable: 'DOCKER_USERNAME',
//                    passwordVariable: 'DOCKER_PASSWORD'
//                )]) {
//                    bat '''
//                    @echo off
//                    whoami
//
//                    "C:\Users\Sanket\AppData\Local\Programs\DockerDesktop\resources\bin\docker.exe" version
//
//                    "C:\Users\Sanket\AppData\Local\Programs\DockerDesktop\resources\bin\docker.exe" context show
//                        @echo off
//                        set DOCKER_EXE="C:\\Users\\Sanket\\AppData\\Local\\Programs\\DockerDesktop\\resources\\bin\\docker.exe"
//
//                        echo %DOCKER_PASSWORD%| %DOCKER_EXE% login -u %DOCKER_USERNAME% --password-stdin
//                        if errorlevel 1 exit /b 1
//
//                        %DOCKER_EXE% tag hello-cicd:%BUILD_NUMBER% %DOCKER_USERNAME%/hello-cicd:%BUILD_NUMBER%
//                        if errorlevel 1 exit /b 1
//
//                        %DOCKER_EXE% push %DOCKER_USERNAME%/hello-cicd:%BUILD_NUMBER%
//                        if errorlevel 1 exit /b 1
//
//                        %DOCKER_EXE% logout
//                    '''
//                }
//            }
//        }



//stage('Docker Diagnostics') {
//    steps {
//        bat '''
//            @echo off
//
//            echo Checking Docker Hub HTTPS Connection...
//
//            curl.exe -I https://registry-1.docker.io/v2/
//
//            echo Checking Docker Auth HTTPS Connection...
//
//            curl.exe -I "https://auth.docker.io/token?service=registry.docker.io"
//        '''
//    }
//}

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

                $process = New-Object System.Diagnostics.Process
                $process.StartInfo.FileName = $docker
                $process.StartInfo.Arguments = "login -u $env:DOCKER_USERNAME --password-stdin"
                $process.StartInfo.UseShellExecute = $false
                $process.StartInfo.RedirectStandardInput = $true
                $process.StartInfo.RedirectStandardOutput = $true
                $process.StartInfo.RedirectStandardError = $true
                $process.StartInfo.CreateNoWindow = $true

                $process.Start() | Out-Null

                $process.StandardInput.WriteLine($env:DOCKER_PASSWORD)
                $process.StandardInput.Close()

                $stdout = $process.StandardOutput.ReadToEnd()
                $stderr = $process.StandardError.ReadToEnd()

                $process.WaitForExit()

                Write-Output $stdout

                if ($process.ExitCode -ne 0) {
                    Write-Error "Docker Hub login failed. $stderr"
                }

                & $docker tag "hello-cicd:$env:BUILD_NUMBER" "$env:DOCKER_USERNAME/hello-cicd:$env:BUILD_NUMBER"

                if ($LASTEXITCODE -ne 0) {
                    throw "Docker image tagging failed"
                }

                & $docker push "$env:DOCKER_USERNAME/hello-cicd:$env:BUILD_NUMBER"

                if ($LASTEXITCODE -ne 0) {
                    throw "Docker image push failed"
                }

                & $docker logout
            '''
        }
    }
}
        stage('Docker Deploy') {
            steps {
                bat '''
                    "C:\\Users\\Sanket\\AppData\\Local\\Programs\\DockerDesktop\\resources\\bin\\docker.exe" stop hello-cicd-container 2>NUL
                    "C:\\Users\\Sanket\\AppData\\Local\\Programs\\DockerDesktop\\resources\\bin\\docker.exe" rm hello-cicd-container 2>NUL
                    "C:\\Users\\Sanket\\AppData\\Local\\Programs\\DockerDesktop\\resources\\bin\\docker.exe" run -d --name hello-cicd-container -p 8082:8080 hello-cicd:%BUILD_NUMBER%
                '''
            }
        }

    }
}