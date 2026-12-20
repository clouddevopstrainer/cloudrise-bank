pipeline {
 agent any
 environment { DOCKERHUB_USER = 'REPLACE_ME' }
 stages {
  stage('Checkout') { steps { checkout scm } }
  stage('Build and Test') { steps { sh 'mvn -B clean verify' } post { always { junit 'target/surefire-reports/*.xml' } } }
  stage('Docker Build') { steps { sh 'docker build -t "$DOCKERHUB_USER/cloudrise-bank:$BUILD_NUMBER" .' } }
  stage('Push') { steps { withCredentials([usernamePassword(credentialsId: 'dockerhub', usernameVariable: 'DH_USER', passwordVariable: 'DH_TOKEN')]) { sh '''set +x
 export DOCKER_CONFIG=$(mktemp -d)
 trap 'rm -rf "$DOCKER_CONFIG"' EXIT
 printf '%s' "$DH_TOKEN" | docker login -u "$DH_USER" --password-stdin
 docker push "$DOCKERHUB_USER/cloudrise-bank:$BUILD_NUMBER"
 ''' } } }
  stage('Deploy') { steps { sshagent(credentials: ['kube-ssh']) { sh 'ssh -o StrictHostKeyChecking=yes ubuntu@KUBE_PRIVATE_IP kubectl set image deployment/bank bank="$DOCKERHUB_USER/cloudrise-bank:$BUILD_NUMBER"; ssh -o StrictHostKeyChecking=yes ubuntu@KUBE_PRIVATE_IP kubectl rollout status deployment/bank --timeout=180s' } } }
 }
}
