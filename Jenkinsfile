
pipeline {

    agent any

    tools {
        maven 'Maven3'
    }

    stages {

        stage('Checkout') {
            steps {
                echo 'Getting project source code'
                checkout scm
            }
        }

        stage('Build Backend JAR') {
            steps {
                echo 'Building backend JAR with Maven'

                sh 'mvn -B clean package -pl product-backend'
            }
        }

        stage('Archive JAR') {
            steps {
                archiveArtifacts(
                    artifacts: 'product-backend/target/*.jar',
                    fingerprint: true
                )
            }
        }
    }

    post {
        success {
            echo 'Backend JAR generated successfully!'
        }

        failure {
            echo 'Backend build failed!'
        }
    }
}
