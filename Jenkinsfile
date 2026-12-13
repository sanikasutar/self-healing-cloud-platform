pipeline {
    agent any

    options {
        timestamps()
        disableConcurrentBuilds()
    }

    environment {
        EC2_HOST = '34.227.52.66'
        IMAGE_NAME = 'ghcr.io/sanikasutar/self-healing-cloud-platform'
        CONTAINER_NAME = 'self-healing-app'
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Deploy to AWS') {
            steps {
                withCredentials([
                    sshUserPrivateKey(
                        credentialsId: 'aws-ec2-ssh',
                        keyFileVariable: 'SSH_KEY',
                        usernameVariable: 'SSH_USER'
                    )
                ]) {
                    sh '''
                        set -eu

                        mkdir -p "$HOME/.ssh"
                        chmod 700 "$HOME/.ssh"

                        ssh-keyscan -H "$EC2_HOST" >> "$HOME/.ssh/known_hosts"
                        chmod 600 "$HOME/.ssh/known_hosts"

                        ssh -i "$SSH_KEY" \
                            -o BatchMode=yes \
                            -o StrictHostKeyChecking=yes \
                            "$SSH_USER@$EC2_HOST" \
                            "IMAGE_TAG=$GIT_COMMIT bash -s" <<'REMOTE'

                        set -eu

                        CONTAINER="self-healing-app"
                        IMAGE="ghcr.io/sanikasutar/self-healing-cloud-platform:$IMAGE_TAG"

                        PREVIOUS_IMAGE=$(docker inspect \
                            --format='{{.Config.Image}}' "$CONTAINER" 2>/dev/null || true)

                        echo "Deploying image: $IMAGE"

                        # Wait for GitHub Actions to publish the image
                        attempt=1
                        until docker pull "$IMAGE"; do
                            if [ "$attempt" -ge 18 ]; then
                                echo "Image was not published. Deployment aborted."
                                exit 1
                            fi
                            echo "Image not available yet. Retrying..."
                            sleep 10
                            attempt=$((attempt + 1))
                        done

                        # Remove previous container
                        docker rm -f "$CONTAINER" >/dev/null 2>&1 || true

                        # Start application
                        run_app() {
                            docker run -d \
                                --name "$CONTAINER" \
                                --restart unless-stopped \
                                -p 127.0.0.1:8080:8000 \
                                --memory=192m \
                                --cpus=0.5 \
                                --pids-limit=100 \
                                --read-only \
                                --tmpfs /tmp:size=16m \
                                --security-opt=no-new-privileges:true \
                                --cap-drop=ALL \
                                -e ENABLE_FAILURE_INJECTION=false \
                                "$1"
                        }

                        run_app "$IMAGE"

                        # Verify application health
                        for attempt in $(seq 1 20); do
                            STATUS=$(docker inspect \
                                --format='{{.State.Health.Status}}' \
                                "$CONTAINER" 2>/dev/null || echo starting)

                            if [ "$STATUS" = "healthy" ]; then
                                echo "Deployment successful!"
                                docker ps --filter name="$CONTAINER"
                                exit 0
                            fi

                            sleep 3
                        done

                        # Rollback if deployment is unhealthy
                        echo "Deployment failed. Starting rollback..."

                        docker logs "$CONTAINER" || true
                        docker rm -f "$CONTAINER" || true

                        if [ -n "$PREVIOUS_IMAGE" ]; then
                            echo "Restoring: $PREVIOUS_IMAGE"
                            run_app "$PREVIOUS_IMAGE"
                        else
                            echo "No previous image available."
                        fi

                        exit 1

REMOTE
                    '''
                }
            }
        }
    }

    post {
        success {
            echo 'AWS deployment completed successfully!'
        }
        failure {
            echo 'Deployment failed. Check logs and rollback status.'
        }
    }
}
