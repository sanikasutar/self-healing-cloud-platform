# Self-Healing Cloud Platform

![CI](https://github.com/sanikasutar/self-healing-cloud-platform/actions/workflows/ci.yml/badge.svg)

An automated cloud application platform built using AWS, Docker,
GitHub Actions, Jenkins, Terraform, Prometheus and Grafana.

## Architecture

```mermaid
flowchart TD
    A[Developer Pushes Code] --> B[GitHub Repository]
    B --> C[GitHub Actions CI]
    C --> D[Pytest]
    D --> E[Docker Build]
    E --> F[Trivy Security Scan]
    F --> G[GitHub Container Registry]
    B --> H[Jenkins Poll SCM]
    G --> H
    H --> I[SSH Deployment to AWS EC2]
    I --> J[Docker Container]
    J --> K[Health Checks]
    K --> L[Self-Healing Monitor]
    J --> M[Prometheus]
    M --> N[Grafana]
