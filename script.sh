#!/bin/bash

echo "🚀 Creating full EdgeCacheX monorepo structure..."

# Root
mkdir -p edgecachex
cd edgecachex

# --------------------------
# Go Microservices
# --------------------------
echo "📦 Creating Go services..."
mkdir -p go/{controlplane,metadata,routing,globalcache,agent,common}
touch go/controlplane/main.go
touch go/metadata/main.go
touch go/routing/main.go
touch go/globalcache/main.go
touch go/agent/main.go

# Common utils
mkdir -p go/common/{config,logging,models,clients}
touch go/common/config/config.go
touch go/common/logging/logging.go
touch go/common/models/models.go
touch go/common/clients/redis_client.go

# --------------------------
# Python AI Microservices
# --------------------------
echo "🧠 Creating Python AI engine..."
mkdir -p python/{predictor,costengine}
touch python/predictor/__init__.py
touch python/predictor/predictor.py
touch python/costengine/__init__.py
touch python/costengine/cost_optimizer.py

# --------------------------
# Helm Charts
# --------------------------
echo "📦 Creating Helm chart skeleton..."
mkdir -p helm/{controlplane,metadata,routing,globalcache,agent}

for service in controlplane metadata routing globalcache agent
do
  mkdir -p helm/$service/templates
  cat <<EOF > helm/$service/Chart.yaml
apiVersion: v2
name: $service
description: Helm chart for EdgeCacheX $service service
type: application
version: 0.1.0
appVersion: "0.1.0"
EOF

  cat <<EOF > helm/$service/values.yaml
replicaCount: 2

image:
  repository: your-ecr-repo/$service
  tag: "latest"
  pullPolicy: IfNotPresent

service:
  type: ClusterIP
  port: 8080

resources: {}
EOF
done

# DaemonSet for agent
cat <<EOF > helm/agent/templates/daemonset.yaml
apiVersion: apps/v1
kind: DaemonSet
metadata:
  name: edgecachex-agent
spec:
  selector:
    matchLabels:
      app: edgecachex-agent
  template:
    metadata:
      labels:
        app: edgecachex-agent
    spec:
      containers:
      - name: agent
        image: your-ecr-repo/agent:latest
        ports:
        - containerPort: 8080
EOF

# --------------------------
# FluxCD (GitOps) Structure
# --------------------------
echo "🔄 Creating FluxCD GitOps folders..."
mkdir -p deploy/flux/clusters/{dev,stage,prod}
mkdir -p deploy/flux/apps

# Sample Flux CD app sync file
cat <<EOF > deploy/flux/clusters/dev/apps.yaml
apiVersion: source.toolkit.fluxcd.io/v1
kind: GitRepository
metadata:
  name: edgecachex
  namespace: flux-system
spec:
  interval: 1m
  url: https://github.com/YOUR_ORG/edgecachex
  ref:
    branch: main
---
apiVersion: helm.toolkit.fluxcd.io/v2
kind: HelmRelease
metadata:
  name: controlplane
  namespace: edgecachex
spec:
  interval: 1m
  chart:
    spec:
      chart: controlplane
      sourceRef:
        kind: GitRepository
        name: edgecachex
  values: {}
EOF

# --------------------------
# Crossplane Configs
# --------------------------
echo "⚙️ Creating Crossplane provider configs..."
mkdir -p deploy/crossplane/{providers,compositions}

cat <<EOF > deploy/crossplane/providers/provider-aws.yaml
apiVersion: pkg.crossplane.io/v1
kind: Provider
metadata:
  name: provider-aws
spec:
  package: xpkg.upbound.io/upbound/provider-aws:v0.40.0
EOF

# --------------------------
# Terraform Bootstrap
# --------------------------
echo "📐 Creating Terraform AWS bootstrap..."
mkdir -p deploy/terraform

cat <<EOF > deploy/terraform/main.tf
terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

# EKS, VPC, Redis, DynamoDB etc will go here
EOF

# --------------------------
# Additional Folders
# --------------------------
mkdir -p docs
touch README.md

echo "🎉 EdgeCacheX monorepo structure created successfully!"
