# Kubernetes Complete Practice Project

A comprehensive hands-on Kubernetes project covering deployment, configuration, networking, storage, scaling, monitoring, security, and troubleshooting.

## 📋 Table of Contents

1. [Project Setup](#project-setup)
2. [Basic Setup & Verification](#1-basic-setup--verification)
3. [Configuration & Secrets](#2-configuration--secrets)
4. [Networking & Services](#3-networking--services)
5. [Storage & Persistence](#4-storage--persistence)
6. [Scaling & Availability](#5-scaling--availability)
7. [Monitoring & Logging](#6-monitoring--logging)
8. [CI/CD & Image Management](#7-cicd--image-management)
9. [Security](#8-security)
10. [Advanced & Troubleshooting](#9-advanced--troubleshooting)

## Project Setup

### Prerequisites

- Kubernetes cluster (minikube, kind, or cloud provider)
- kubectl configured
- Docker installed
- Basic understanding of YAML

### Quick Start

```bash
# Clone and navigate to project
git clone <your-repo>
cd k8s-project-plus

# Start with basic setup
kubectl apply -f 01-basic-setup/
```

## 🔹 1. Basic Setup & Verification

### Objectives
- Deploy applications using Deployment + Service
- Verify pod status and logs
- Expose applications externally
- Practice scaling and rolling updates

### Exercises

#### 1.1 Deploy Sample Application

```bash
# Deploy the sample web application
kubectl apply -f 01-basic-setup/01-webapp-deployment.yaml
kubectl apply -f 01-basic-setup/02-webapp-service.yaml

# Verify deployment
kubectl get deployments
kubectl get pods
kubectl get services
```

#### 1.2 Check Pod Status and Logs

```bash
# Get pod details
kubectl get pods -o wide
kubectl describe pod <pod-name>

# Check logs
kubectl logs <pod-name>
kubectl logs -f <pod-name>  # Follow logs

# Check logs for all pods in deployment
kubectl logs -l app=webapp
```

#### 1.3 External Access Testing

```bash
# For NodePort service
kubectl get svc webapp-service
# Note the NodePort and test with: curl http://<node-ip>:<nodeport>

# For LoadBalancer (if supported)
kubectl get svc webapp-loadbalancer
# Wait for EXTERNAL-IP and test: curl http://<external-ip>

# Port forwarding for testing
kubectl port-forward svc/webapp-service 8080:80
# Test: curl http://localhost:8080
```

#### 1.4 Manual Scaling

```bash
# Scale up
kubectl scale deployment webapp --replicas=5

# Verify scaling
kubectl get pods
kubectl get deployment webapp

# Scale down
kubectl scale deployment webapp --replicas=2
```

#### 1.5 Rolling Updates and Rollbacks

```bash
# Update application image
kubectl set image deployment/webapp webapp=nginx:1.21

# Monitor rollout
kubectl rollout status deployment/webapp
kubectl rollout history deployment/webapp

# Rollback if needed
kubectl rollout undo deployment/webapp
kubectl rollout undo deployment/webapp --to-revision=1
```

### 📁 Files Structure
```
01-basic-setup/
├── 01-webapp-deployment.yaml
├── 02-webapp-service.yaml
├── 03-webapp-loadbalancer.yaml
└── exercises.md
```

---

## 🔹 2. Configuration & Secrets

### Objectives
- Use ConfigMaps for application configuration
- Manage sensitive data with Secrets
- Practice hot-reloading configurations

### Exercises

#### 2.1 ConfigMap as Environment Variables

```bash
# Create ConfigMap
kubectl apply -f 02-config-secrets/01-app-configmap.yaml

# Deploy app with ConfigMap
kubectl apply -f 02-config-secrets/02-app-with-config.yaml

# Verify environment variables
kubectl exec -it <pod-name> -- env | grep APP_
```

#### 2.2 ConfigMap as Volume Mount

```bash
# Deploy app with mounted config
kubectl apply -f 02-config-secrets/03-app-with-config-volume.yaml

# Check mounted files
kubectl exec -it <pod-name> -- ls -la /etc/config/
kubectl exec -it <pod-name> -- cat /etc/config/app.properties
```

#### 2.3 Secrets Management

```bash
# Create secret from literal
kubectl create secret generic app-secret \
  --from-literal=db-user=admin \
  --from-literal=db-password=secretpassword

# Or apply from file
kubectl apply -f 02-config-secrets/04-app-secret.yaml

# Use secret in deployment
kubectl apply -f 02-config-secrets/05-app-with-secret.yaml

# Verify secret usage
kubectl exec -it <pod-name> -- printenv | grep DB_
```

#### 2.4 Update ConfigMap/Secret Without Restart

```bash
# Update ConfigMap
kubectl patch configmap app-config -p '{"data":{"app.env":"production"}}'

# For volume-mounted configs, changes reflect automatically
# For env vars, restart is needed:
kubectl rollout restart deployment/webapp

# Monitor the restart
kubectl rollout status deployment/webapp
```

### 📁 Files Structure
```
02-config-secrets/
├── 01-app-configmap.yaml
├── 02-app-with-config.yaml
├── 03-app-with-config-volume.yaml
├── 04-app-secret.yaml
├── 05-app-with-secret.yaml
└── exercises.md
```

---

## 🔹 3. Networking & Services

### Objectives
- Understand different service types
- Configure Ingress routing
- Implement network policies

### Exercises

#### 3.1 Service Types Testing

```bash
# ClusterIP (internal only)
kubectl apply -f 03-networking/01-clusterip-service.yaml
kubectl run test-pod --image=busybox --rm -it -- /bin/sh
# Inside pod: wget -qO- http://webapp-clusterip:80

# NodePort (external via node)
kubectl apply -f 03-networking/02-nodeport-service.yaml
curl http://<node-ip>:<nodeport>

# LoadBalancer (external via LB)
kubectl apply -f 03-networking/03-loadbalancer-service.yaml
kubectl get svc -w  # Watch for external IP
```

#### 3.2 Ingress Configuration

```bash
# Install Ingress Controller (NGINX)
kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/controller-v1.8.1/deploy/static/provider/cloud/deploy.yaml

# Wait for controller
kubectl wait --namespace ingress-nginx \
  --for=condition=ready pod \
  --selector=app.kubernetes.io/component=controller \
  --timeout=120s

# Apply Ingress rules
kubectl apply -f 03-networking/04-ingress.yaml

# Test routing
curl -H "Host: myapp.local" http://<ingress-ip>/
curl -H "Host: api.local" http://<ingress-ip>/api/
```

#### 3.3 Network Policies

```bash
# Create test namespaces and pods
kubectl apply -f 03-networking/05-network-policy-setup.yaml

# Apply network policy
kubectl apply -f 03-networking/06-network-policy.yaml

# Test connectivity
kubectl exec -n frontend frontend-pod -- curl backend-service.backend:80
kubectl exec -n database database-pod -- curl frontend-service.frontend:80
```

### 📁 Files Structure
```
03-networking/
├── 01-clusterip-service.yaml
├── 02-nodeport-service.yaml
├── 03-loadbalancer-service.yaml
├── 04-ingress.yaml
├── 05-network-policy-setup.yaml
├── 06-network-policy.yaml
└── exercises.md
```

---

## 🔹 4. Storage & Persistence

### Objectives
- Create and use Persistent Volumes
- Practice dynamic provisioning
- Test data persistence

### Exercises

#### 4.1 Static PV and PVC

```bash
# Create PV and PVC
kubectl apply -f 04-storage/01-persistent-volume.yaml
kubectl apply -f 04-storage/02-persistent-volume-claim.yaml

# Verify PVC binding
kubectl get pv,pvc

# Deploy app with persistent storage
kubectl apply -f 04-storage/03-app-with-pvc.yaml
```

#### 4.2 Dynamic Provisioning

```bash
# Create storage class
kubectl apply -f 04-storage/04-storage-class.yaml

# Create dynamic PVC
kubectl apply -f 04-storage/05-dynamic-pvc.yaml

# Deploy app with dynamic storage
kubectl apply -f 04-storage/06-app-with-dynamic-storage.yaml
```

#### 4.3 Data Persistence Testing

```bash
# Write data to persistent volume
kubectl exec -it <pod-name> -- /bin/sh
echo "Persistent data test" > /data/test.txt
exit

# Delete and recreate pod
kubectl delete pod <pod-name>
kubectl get pods  # Wait for new pod

# Verify data persistence
kubectl exec -it <new-pod-name> -- cat /data/test.txt
```

### 📁 Files Structure
```
04-storage/
├── 01-persistent-volume.yaml
├── 02-persistent-volume-claim.yaml
├── 03-app-with-pvc.yaml
├── 04-storage-class.yaml
├── 05-dynamic-pvc.yaml
├── 06-app-with-dynamic-storage.yaml
└── exercises.md
```

---

## 🔹 5. Scaling & Availability

### Objectives
- Implement Horizontal Pod Autoscaler
- Configure Pod Disruption Budgets
- Test high availability scenarios

### Exercises

#### 5.1 Horizontal Pod Autoscaler

```bash
# Install metrics server
kubectl apply -f 05-scaling/01-metrics-server.yaml

# Deploy app with resource requests
kubectl apply -f 05-scaling/02-app-with-resources.yaml

# Create HPA
kubectl apply -f 05-scaling/03-hpa.yaml

# Monitor HPA
kubectl get hpa
kubectl describe hpa webapp-hpa

# Generate load to test scaling
kubectl run load-generator --image=busybox --rm -it -- /bin/sh
while true; do wget -q -O- http://webapp-service; done
```

#### 5.2 Pod Disruption Budget

```bash
# Apply PDB
kubectl apply -f 05-scaling/04-pod-disruption-budget.yaml

# Test disruption
kubectl drain <node-name> --ignore-daemonsets --delete-emptydir-data

# Verify minimum pods maintained
kubectl get pods
```

#### 5.3 High Availability Testing

```bash
# Deploy multi-replica application
kubectl apply -f 05-scaling/05-ha-deployment.yaml

# Simulate pod failures
kubectl delete pod <pod-name>

# Monitor recovery
kubectl get pods -w

# Test node failure simulation
kubectl cordon <node-name>
kubectl delete pod <pod-on-cordoned-node>
```

### 📁 Files Structure
```
05-scaling/
├── 01-metrics-server.yaml
├── 02-app-with-resources.yaml
├── 03-hpa.yaml
├── 04-pod-disruption-budget.yaml
├── 05-ha-deployment.yaml
└── exercises.md
```

---

## 🔹 6. Monitoring & Logging

### Objectives
- Monitor resource usage
- Configure health checks
- Set up centralized logging

### Exercises

#### 6.1 Resource Monitoring

```bash
# Check resource usage
kubectl top nodes
kubectl top pods
kubectl top pods --all-namespaces

# Detailed resource inspection
kubectl describe node <node-name>
kubectl get pods -o wide
```

#### 6.2 Health Probes

```bash
# Deploy app with health checks
kubectl apply -f 06-monitoring/01-app-with-probes.yaml

# Test probe failures
kubectl exec -it <pod-name> -- rm /tmp/healthy
kubectl get pods  # Watch for restart

# Check probe events
kubectl describe pod <pod-name>
```

#### 6.3 Logging Setup

```bash
# Deploy Fluentd DaemonSet
kubectl apply -f 06-monitoring/02-fluentd-daemonset.yaml

# Deploy sample logging app
kubectl apply -f 06-monitoring/03-logging-app.yaml

# Check logs collection
kubectl logs -n kube-system -l k8s-app=fluentd-logging
```

### 📁 Files Structure
```
06-monitoring/
├── 01-app-with-probes.yaml
├── 02-fluentd-daemonset.yaml
├── 03-logging-app.yaml
└── exercises.md
```

---

## 🔹 7. CI/CD & Image Management

### Objectives
- Practice image updates
- Test deployment strategies
- Implement blue-green deployments

### Exercises

#### 7.1 Image Updates

```bash
# Build and tag new image
docker build -t myapp:v2 07-cicd/sample-app/

# Push to registry
docker tag myapp:v2 your-registry/myapp:v2
docker push your-registry/myapp:v2

# Update deployment
kubectl set image deployment/webapp webapp=your-registry/myapp:v2

# Monitor rollout
kubectl rollout status deployment/webapp
```

#### 7.2 Deployment Strategies

```bash
# RollingUpdate (default)
kubectl apply -f 07-cicd/01-rolling-update.yaml

# Recreate strategy
kubectl apply -f 07-cicd/02-recreate-strategy.yaml

# Monitor strategy behavior
kubectl get pods -w
```

#### 7.3 Blue-Green Deployment

```bash
# Deploy blue version
kubectl apply -f 07-cicd/03-blue-deployment.yaml

# Deploy green version
kubectl apply -f 07-cicd/04-green-deployment.yaml

# Switch traffic
kubectl patch service webapp-service -p '{"spec":{"selector":{"version":"green"}}}'

# Rollback if needed
kubectl patch service webapp-service -p '{"spec":{"selector":{"version":"blue"}}}'
```

### 📁 Files Structure
```
07-cicd/
├── sample-app/
│   ├── Dockerfile
│   ├── app.js
│   └── package.json
├── 01-rolling-update.yaml
├── 02-recreate-strategy.yaml
├── 03-blue-deployment.yaml
├── 04-green-deployment.yaml
└── exercises.md
```

---

## 🔹 8. Security

### Objectives
- Implement pod security standards
- Configure RBAC
- Apply resource quotas

### Exercises

#### 8.1 Pod Security

```bash
# Deploy with security context
kubectl apply -f 08-security/01-secure-pod.yaml

# Verify non-root user
kubectl exec -it secure-pod -- id

# Test resource limits
kubectl apply -f 08-security/02-resource-limits.yaml
```

#### 8.2 RBAC Configuration

```bash
# Create service account
kubectl apply -f 08-security/03-service-account.yaml

# Create role and binding
kubectl apply -f 08-security/04-rbac.yaml

# Test permissions
kubectl auth can-i get pods --as=system:serviceaccount:default:webapp-sa
kubectl auth can-i delete deployments --as=system:serviceaccount:default:webapp-sa
```

#### 8.3 Resource Quotas

```bash
# Create namespace with quotas
kubectl apply -f 08-security/05-namespace-quota.yaml

# Try to exceed quota
kubectl apply -f 08-security/06-quota-test.yaml

# Check quota usage
kubectl describe quota -n test-namespace
```

### 📁 Files Structure
```
08-security/
├── 01-secure-pod.yaml
├── 02-resource-limits.yaml
├── 03-service-account.yaml
├── 04-rbac.yaml
├── 05-namespace-quota.yaml
├── 06-quota-test.yaml
└── exercises.md
```

---

## 🔹 9. Advanced & Troubleshooting

### Objectives
- Debug applications effectively
- Practice disaster recovery
- Simulate cluster upgrades

### Exercises

#### 9.1 Debugging Techniques

```bash
# Debug failing pods
kubectl get pods
kubectl describe pod <failing-pod>
kubectl logs <failing-pod>

# Execute into pods
kubectl exec -it <pod-name> -- /bin/sh

# Use ephemeral containers (K8s 1.25+)
kubectl debug <pod-name> -it --image=busybox --target=<container-name>

# Network debugging
kubectl run netshoot --image=nicolaka/netshoot --rm -it -- /bin/bash
```

#### 9.2 Node Management

```bash
# Drain node for maintenance
kubectl drain <node-name> --ignore-daemonsets --delete-emptydir-data

# Mark node unschedulable
kubectl cordon <node-name>

# Bring node back
kubectl uncordon <node-name>

# Check node conditions
kubectl describe node <node-name>
```

#### 9.3 Backup and Recovery

```bash
# Install Velero (example)
kubectl apply -f 09-advanced/01-velero-setup.yaml

# Create backup
kubectl apply -f 09-advanced/02-backup-schedule.yaml

# Simulate disaster and restore
kubectl delete namespace production
velero restore create --from-backup production-backup
```

### 📁 Files Structure
```
09-advanced/
├── 01-velero-setup.yaml
├── 02-backup-schedule.yaml
├── debugging-guide.md
└── exercises.md
```

---

## 🚀 Quick Commands Reference

### Essential kubectl Commands

```bash
# Cluster info
kubectl cluster-info
kubectl get nodes
kubectl get namespaces

# Workload management
kubectl get pods -A
kubectl get deployments
kubectl get services
kubectl get ingress

# Debugging
kubectl describe <resource> <name>
kubectl logs <pod-name>
kubectl exec -it <pod-name> -- /bin/sh

# Resource management
kubectl apply -f <file>
kubectl delete -f <file>
kubectl scale deployment <name> --replicas=<number>

# Monitoring
kubectl top nodes
kubectl top pods
kubectl get events --sort-by=.metadata.creationTimestamp
```

### Useful Aliases

```bash
alias k='kubectl'
alias kgp='kubectl get pods'
alias kgs='kubectl get svc'
alias kgd='kubectl get deployments'
alias kdp='kubectl describe pod'
alias kl='kubectl logs'
```

## 📚 Additional Resources

- [Kubernetes Official Documentation](https://kubernetes.io/docs/)
- [kubectl Cheat Sheet](https://kubernetes.io/docs/reference/kubectl/cheatsheet/)
- [Kubernetes Best Practices](https://kubernetes.io/docs/concepts/configuration/overview/)

## 🤝 Contributing

Feel free to add more exercises, improve existing ones, or fix any issues you find.

## 📝 License

This project is licensed under the MIT License.