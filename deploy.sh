#!/bin/bash
set -euo pipefail

# config
PROJECT_ID="carbonplan-test"
REGION="us-central1"
REPO="carbonplan-apps"
IMAGE="cp-bm-test" # cp = carbonplan, bm = biomass
SERVICE="forest-carbon-app"
TAG="latest"

# create full image path
FULL_IMAGE="${REGION}-docker.pkg.dev/${PROJECT_ID}/${REPO}/${IMAGE}:${TAG}"

# enable artifact registry (once per project)
# gcloud services enable artifactregistry.googleapis.com run.googleapis.com

# ----------------------------------------------------------------
# Setup artifact registry
# ----------------------------------------------------------------

# create a docker repo (one time per repo)
gcloud artifacts repositories create "$REPO" \
    --repository-format=docker \
    --location="$REGION" \
    --description="carbonplan next.js app images"

# authenticate docker to artifact registry
gcloud auth configure-docker "${REGION}-docker.pkg.dev"

# ----------------------------------------------------------------
# Build & push (M4 Mac -> build linux/amd64 for Cloud Run)
# ----------------------------------------------------------------

# ensure buildx builder exists and is in use
BUILDER="cpbuilder"
if ! docker buildx inspect "$BUILDER" >/dev/null 2>&1; then
    docker buildx create --name "$BUILDER" --use
else
    docker buildx use "$BUILDER"
fi

# build for Cloud Run and push directly (no local docker push step needed)
docker buildx build \
    --platform linux/amd64 \
    -t "$FULL_IMAGE" \
    --push .

# ----------------------------------------------------------------
# Deploy image to cloud run
# ----------------------------------------------------------------

gcloud run deploy "$SERVICE" \
    --image="$FULL_IMAGE" \
    --platform=managed \
    --region="$REGION" \
    --allow-unauthenticated \
    --port=8080

