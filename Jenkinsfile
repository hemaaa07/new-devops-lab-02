pipeline {
    agent 
    {
        label 'agent-shared-5'
    }
    tools {
        jdk 'jdk27'
    }
    environment {
        APP_NAME = 'sre-lab'
        greetings = 'Building.. ${env.JOB_NAME}'
        AWS_DEFAULT_REGION = 'us-east-2'
        AWS_ACCESS_KEY_ID = credentials('user6-accesskey')
        AWS_SECRET_ACCESS_KEY = credentials('user6-secretkey')
    }
    parameters{
        string (name:'TARGET',defaultValue:'dev',description:'Environment Value')
        choice (name:'LEVEL',choices : ['quick','full',],description : 'How much to run')
        booleanParam (name : 'Fail_on_purpose',defaultValue:false,description:'Fail the  build')
    }
    stages {
        stage('Always run'){
            steps{
                echo "Target is ${params.TARGET}, level is ${params.LEVEL}"
            }
        }
        stage('when full') {
            when { expression { params.LEVEL == 'full'}}
                steps {
                    echo "Running the full set"
                }
        }
        stage('Host') {
            steps {
                script {
                    sh 'hostname'
                }
            }
        }
        stage("versions") {
            steps {
                script {
                    sh '''
                        git --version
                        docker --version
                        terraform --version
                        python3 --version
                    '''
                }
            }
        }
        stage("environment") {
            steps {
                script {
                    echo "${greetings}, build number ${env.BUILD_NUMBER}"
                }
            }
        }
        stage('plan') {
            steps {
                dir('terraform-ec2') {
                    sh '''
                aws sts get-caller-identity
                terraform init
                terraform plan
                terraform apply 
                '''
                }
            }
        }
    }
}