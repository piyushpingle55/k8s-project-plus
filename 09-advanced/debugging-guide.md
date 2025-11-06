# Kubernetes Debugging and Troubleshooting Guide

## 1. Basic Debugging Commands

### Pod Debugging
```bash
# Get pod status
kubectl get pods
kubectl get pods -o wide
kubectl get pods --show-labels

# Describe pod for detailed info
kubectl describe pod <pod-name>

# Check pod logs
kubectl logs <pod-name>
kubectl logs <pod-name> -c <container-name>  # For multi-container pods
kubectl logs -f <pod-name>  # Follow logs
kubectl logs --previous <pod-name>  # Previous container logs

# Execute into pod
kubectl exec -it <pod-name> -- /bin/bash
kubectl exec -it <pod-name> -c <container-name> -- /bin/sh

# Port forward for testing
kubectl port-forward pod/<pod-name> 8080:80
```

### Deployment and Service Debugging
```bash
# Check deployment status
kubectl get deployments
kubectl describe deployment <deployment-name>
kubectl rollout status deployment/<deployment-name>

# Check service endpoints
kubectl get svc
kubectl describe svc <service-name>
kubectl get endpoints <service-name>

# Check ingress
kubectl get ingress
kubectl describe ingress <ingress-name>
```

## 2. Resource Investigation

### Cluster-level Debugging
```bash
# Check cluster info
kubectl cluster-info
kubectl cluster-info dump

# Check node status
kubectl get nodes
kubectl describe node <node-name>
kubectl top nodes

# Check events
kubectl get events --sort-by=.metadata.creationTimestamp
kubectl get events --field-selector involvedObject.name=<pod-name>

# Check resource usage
kubectl top pods
kubectl top pods --all-namespaces
```

### Network Debugging
```bash
# Test pod networking
kubectl run netshoot --image=nicolaka/netshoot --rm -it -- /bin/bash

# Inside netshoot pod:
# - ping <pod-ip>
# - nslookup <service-name>
# - curl <service-name>:<port>
# - traceroute <destination>

# Check DNS
kubectl run dnsutils --image=tutum/dnsutils --rm -it -- nslookup kubernetes.default
```

## 3. Application-specific Debugging

### Container Issues
```bash
# Check container status
kubectl get pods -o jsonpath='{.items[*].status.containerStatuses[*]}'

# Inspect container spec
kubectl get pod <pod-name> -o yaml

# Check resource constraints
kubectl describe pod <pod-name> | grep -A 5 Limits
kubectl describe pod <pod-name> | grep -A 5 Requests
```

### Storage Issues
```bash
# Check PV and PVC status
kubectl get pv,pvc
kubectl describe pv <pv-name>
kubectl describe pvc <pvc-name>

# Check storage class
kubectl get storageclass
kubectl describe storageclass <storage-class-name>
```

## 4. Advanced Debugging Techniques

### Using Ephemeral Containers (K8s 1.25+)
```bash
# Add debug container to running pod
kubectl debug <pod-name> -it --image=busybox --target=<container-name>

# Debug node by creating pod on specific node
kubectl debug node/<node-name> -it --image=busybox
```

### Debugging with Custom Images
```bash
# Use debug-friendly images
kubectl run debug-pod --image=nicolaka/netshoot --rm -it -- /bin/bash
kubectl run debug-pod --image=busybox:1.28 --rm -it -- /bin/sh

# Copy files from pods
kubectl cp <pod-name>:/path/to/file ./local-file
kubectl cp ./local-file <pod-name>:/path/to/file
```

## 5. Common Issues and Solutions

### Pod Stuck in Pending
**Possible Causes:**
- Insufficient resources
- Node selector/affinity issues
- PVC binding issues
- Image pull issues

**Debug Steps:**
```bash
kubectl describe pod <pod-name>
kubectl get events --field-selector involvedObject.name=<pod-name>
kubectl top nodes
kubectl describe node <node-name>
```

### Pod Stuck in CrashLoopBackOff
**Possible Causes:**
- Application errors
- Missing dependencies
- Resource limits too low
- Health check failures

**Debug Steps:**
```bash
kubectl logs <pod-name>
kubectl logs --previous <pod-name>
kubectl describe pod <pod-name>
kubectl exec -it <pod-name> -- /bin/sh  # If container stays up long enough
```

### Service Not Accessible
**Possible Causes:**
- Label selector mismatch
- Port configuration issues
- Network policies blocking traffic
- Endpoint not ready

**Debug Steps:**
```bash
kubectl get svc <service-name> -o yaml
kubectl get endpoints <service-name>
kubectl describe svc <service-name>
kubectl get pods --show-labels
```

### ImagePullBackOff
**Possible Causes:**
- Image doesn't exist
- Registry authentication issues
- Network connectivity issues

**Debug Steps:**
```bash
kubectl describe pod <pod-name>
kubectl get events --field-selector involvedObject.name=<pod-name>
docker pull <image-name>  # Test locally
```

## 6. Monitoring and Observability

### Resource Monitoring
```bash
# Watch resource usage
watch kubectl top pods
watch kubectl top nodes

# Check resource quotas
kubectl describe quota
kubectl describe limitrange
```

### Application Health
```bash
# Check probe configurations
kubectl get pod <pod-name> -o yaml | grep -A 10 probe

# Test health endpoints
kubectl port-forward pod/<pod-name> 8080:80
curl http://localhost:8080/health
```

## 7. Useful Debug Scripts

### Pod Restart Counter
```bash
#!/bin/bash
# Count pod restarts
kubectl get pods --all-namespaces -o jsonpath='{range .items[*]}{.metadata.namespace}{"\t"}{.metadata.name}{"\t"}{.status.containerStatuses[0].restartCount}{"\n"}{end}' | sort -k3 -nr
```

### Failed Pods
```bash
#!/bin/bash
# List all failed pods
kubectl get pods --all-namespaces --field-selector=status.phase=Failed
```

### Resource Usage Summary
```bash
#!/bin/bash
# Get resource usage summary
echo "=== NODE USAGE ==="
kubectl top nodes
echo -e "\n=== POD USAGE ==="
kubectl top pods --all-namespaces | head -20
```

## 8. Emergency Procedures

### Pod Recovery
```bash
# Force delete stuck pod
kubectl delete pod <pod-name> --grace-period=0 --force

# Restart deployment
kubectl rollout restart deployment/<deployment-name>

# Scale down and up
kubectl scale deployment <deployment-name> --replicas=0
kubectl scale deployment <deployment-name> --replicas=3
```

### Node Maintenance
```bash
# Drain node for maintenance
kubectl drain <node-name> --ignore-daemonsets --delete-emptydir-data

# Cordon node (mark unschedulable)
kubectl cordon <node-name>

# Uncordon node
kubectl uncordon <node-name>
```

Remember: Always check the events first with `kubectl get events --sort-by=.metadata.creationTimestamp` as they often contain the most relevant information for troubleshooting!