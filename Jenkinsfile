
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

                $env:DOCKER_PASSWORD | & $docker login -u $env:DOCKER_USERNAME --password-stdin

                if ($LASTEXITCODE -ne 0) {
                    throw "Docker Hub login failed"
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
