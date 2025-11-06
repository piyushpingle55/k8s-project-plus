# Quick Start Guide

## Prerequisites

1. **Kubernetes Cluster**: You need access to a Kubernetes cluster. Options include:
   - Local: minikube, kind, Docker Desktop
   - Cloud: GKE, EKS, AKS
   - On-premise cluster

2. **kubectl**: Kubernetes command-line tool configured to connect to your cluster

3. **Docker** (optional): For building custom images in CI/CD exercises

## Getting Started

### 1. Verify Prerequisites
```bash
./setup.sh check
```

### 2. Setup Initial Environment
```bash
./setup.sh setup
```

### 3. Run Exercises

#### Run Individual Exercises
```bash
./setup.sh run 1    # Basic Setup & Verification
./setup.sh run 2    # Configuration & Secrets
./setup.sh run 3    # Networking & Services
# ... and so on
```

#### Run All Exercises at Once
```bash
./setup.sh all
```

### 4. Cleanup When Done
```bash
./setup.sh cleanup
```

## Exercise Progression

Follow this recommended order for best learning experience:

1. **Start with Basic Setup** (`./setup.sh run 1`)
   - Learn pod deployment and verification
   - Practice scaling and updates

2. **Configuration Management** (`./setup.sh run 2`)
   - Work with ConfigMaps and Secrets
   - Understand environment variables vs volume mounts

3. **Networking** (`./setup.sh run 3`)
   - Explore different service types
   - Configure Ingress and Network Policies

4. **Storage** (`./setup.sh run 4`)
   - Practice with persistent volumes
   - Test data persistence

5. **Scaling & High Availability** (`./setup.sh run 5`)
   - Configure autoscaling
   - Implement disruption budgets

6. **Monitoring** (`./setup.sh run 6`)
   - Set up health checks
   - Configure logging

7. **CI/CD** (`./setup.sh run 7`)
   - Practice deployment strategies
   - Blue-green deployments

8. **Security** (`./setup.sh run 8`)
   - Implement RBAC
   - Resource quotas and limits

9. **Advanced Topics** (`./setup.sh run 9`)
   - Debugging and troubleshooting
   - Backup and recovery

## Useful Commands During Exercises

### Monitoring Commands
```bash
# Watch pods in real-time
watch kubectl get pods

# Monitor resource usage
watch kubectl top pods

# Check cluster events
kubectl get events --sort-by=.metadata.creationTimestamp

# Follow logs
kubectl logs -f <pod-name>
```

### Debugging Commands
```bash
# Describe resources for detailed info
kubectl describe pod <pod-name>
kubectl describe svc <service-name>

# Execute into pods
kubectl exec -it <pod-name> -- /bin/bash

# Port forward for testing
kubectl port-forward pod/<pod-name> 8080:80
```

### Cleanup Commands
```bash
# Delete specific resources
kubectl delete deployment <name>
kubectl delete service <name>

# Delete all resources with label
kubectl delete all -l app=myapp

# Delete namespace (removes everything in it)
kubectl delete namespace <namespace-name>
```

## Exercise-Specific Notes

### Exercise 1 (Basic Setup)
- Start here to understand fundamental concepts
- Practice with `kubectl get`, `kubectl describe`, `kubectl logs`
- Learn scaling with `kubectl scale`

### Exercise 2 (Configuration)
- Understand difference between ConfigMaps and Secrets
- Practice both environment variables and volume mounts
- Learn hot-reloading vs restart requirements

### Exercise 3 (Networking)
- Test each service type (ClusterIP, NodePort, LoadBalancer)
- Install Ingress controller if not present
- Network policies require CNI plugin support

### Exercise 4 (Storage)
- Verify your cluster supports persistent volumes
- Storage classes depend on your cluster provider
- Test data persistence by deleting and recreating pods

### Exercise 5 (Scaling)
- Requires metrics server installation
- Generate load to test HPA scaling
- Practice node draining for PDB testing

### Exercise 6 (Monitoring)
- Health probes are crucial for production deployments
- Fluentd setup is for learning - use managed solutions in production
- Practice simulating failures

### Exercise 7 (CI/CD)
- Build sample app Docker image for realistic testing
- Practice different deployment strategies
- Blue-green requires careful service selector management

### Exercise 8 (Security)
- Start with pod security contexts
- RBAC testing requires understanding of permissions
- Resource quotas prevent resource exhaustion

### Exercise 9 (Advanced)
- Velero setup requires cloud storage configuration
- Practice debugging techniques thoroughly
- Node management commands affect cluster availability

## Troubleshooting

### Common Issues

1. **Pods stuck in Pending**
   - Check node resources: `kubectl top nodes`
   - Verify image availability
   - Check storage class for PVC binding

2. **Services not accessible**
   - Verify label selectors match pod labels
   - Check endpoints: `kubectl get endpoints`
   - Test with port-forward first

3. **Image pull errors**
   - Verify image name and tag
   - Check registry authentication
   - Test with `docker pull` locally

4. **Resource limitations**
   - Check quotas: `kubectl describe quota`
   - Verify limit ranges
   - Monitor resource usage

### Getting Help

- Check the `exercises.md` file in each directory for detailed instructions
- Use `kubectl explain <resource>` for resource documentation
- Refer to `09-advanced/debugging-guide.md` for troubleshooting techniques

Happy learning! 🚀