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

stage('Docker Diagnostics') {
    steps {
        bat '''
            @echo off

            echo Checking Windows User...
            whoami

            echo Checking Docker Version...
            "C:\\Users\\Sanket\\AppData\\Local\\Programs\\DockerDesktop\\resources\\bin\\docker.exe" version

            echo Checking Docker Context...
            "C:\\Users\\Sanket\\AppData\\Local\\Programs\\DockerDesktop\\resources\\bin\\docker.exe" context show
        '''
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