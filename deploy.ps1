$ErrorActionPreference = "Stop"

Write-Host "Building Docker image..." -ForegroundColor Cyan
docker build -t nextjs-app:latest .
if ($LASTEXITCODE -ne 0) {
    Write-Host "Docker build failed!" -ForegroundColor Red
    exit 1
}

Write-Host "`nSetting up monitoring namespace..." -ForegroundColor Cyan
kubectl apply -f k8s/monitoring-namespace.yaml
if ($LASTEXITCODE -ne 0) {
    Write-Host "Monitoring namespace creation failed!" -ForegroundColor Red
    exit 1
}

Write-Host "`nDeploying Prometheus..." -ForegroundColor Cyan
kubectl apply -f k8s/prometheus.yaml
if ($LASTEXITCODE -ne 0) {
    Write-Host "Prometheus deployment failed!" -ForegroundColor Red
    exit 1
}

Write-Host "`nDeploying Grafana..." -ForegroundColor Cyan
kubectl apply -f k8s/grafana.yaml
if ($LASTEXITCODE -ne 0) {
    Write-Host "Grafana deployment failed!" -ForegroundColor Red
    exit 1
}

Write-Host "`nDeploying application to Kubernetes..." -ForegroundColor Cyan
kubectl apply -f k8s/deployment.yaml
if ($LASTEXITCODE -ne 0) {
    Write-Host "Kubernetes deployment failed!" -ForegroundColor Red
    exit 1
}

Write-Host "`nOptional: Deploying HPA (comment out if not needed)..." -ForegroundColor Yellow
kubectl apply -f k8s/hpa.yaml
if ($LASTEXITCODE -ne 0) {
    Write-Host "HPA deployment failed!" -ForegroundColor Red
    exit 1
}

Write-Host "`nWaiting for rollout to complete..." -ForegroundColor Cyan
kubectl rollout status deployment/nextjs-app

Write-Host "`nWaiting for monitoring stack to be ready..." -ForegroundColor Cyan
kubectl rollout status deployment/prometheus -n monitoring
kubectl rollout status deployment/grafana -n monitoring

Write-Host "`nCurrent pod status:" -ForegroundColor Cyan
kubectl get pods -l app=nextjs-app
Write-Host "`nMonitoring pods:" -ForegroundColor Cyan
kubectl get pods -n monitoring

Write-Host "`n========================================" -ForegroundColor Green
Write-Host "Deployment complete!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host "Application:  http://localhost:30080" -ForegroundColor Cyan
Write-Host "Prometheus:   http://localhost:30090" -ForegroundColor Cyan
Write-Host "Grafana:      http://localhost:30300" -ForegroundColor Cyan
Write-Host "  Username:   admin" -ForegroundColor Yellow
Write-Host "  Password:   admin" -ForegroundColor Yellow
Write-Host "========================================" -ForegroundColor Green
