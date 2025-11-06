# Basic Setup & Verification Exercises

## Exercise 1: Deploy and Verify Application

### Step 1: Deploy the application
```bash
kubectl apply -f 01-webapp-deployment.yaml
kubectl apply -f 02-webapp-service.yaml
```

### Step 2: Verify deployment status
```bash
# Check deployment
kubectl get deployments
kubectl describe deployment webapp

# Check pods
kubectl get pods -l app=webapp
kubectl get pods -o wide

# Check services
kubectl get svc
```

### Step 3: Check application logs
```bash
# Get pod names
kubectl get pods -l app=webapp

# Check logs for specific pod
kubectl logs <pod-name>

# Follow logs in real-time
kubectl logs -f <pod-name>

# Get logs from all pods with label
kubectl logs -l app=webapp
```

## Exercise 2: External Access

### NodePort Testing
```bash
# Get service details
kubectl get svc webapp-service

# Find node IP
kubectl get nodes -o wide

# Test external access
curl http://<node-ip>:30080
```

### LoadBalancer Testing (if supported)
```bash
# Apply LoadBalancer service
kubectl apply -f 03-webapp-loadbalancer.yaml

# Wait for external IP
kubectl get svc webapp-loadbalancer -w

# Test when external IP is available
curl http://<external-ip>
```

### Port Forward Testing
```bash
# Forward local port to service
kubectl port-forward svc/webapp-service 8080:80

# In another terminal, test
curl http://localhost:8080
```

## Exercise 3: Scaling Operations

### Manual Scaling
```bash
# Scale up to 5 replicas
kubectl scale deployment webapp --replicas=5

# Verify scaling
kubectl get pods -l app=webapp
kubectl get deployment webapp

# Scale down to 2 replicas
kubectl scale deployment webapp --replicas=2

# Watch pods termination
kubectl get pods -l app=webapp -w
```

## Exercise 4: Rolling Updates and Rollbacks

### Update Application
```bash
# Check current image
kubectl describe deployment webapp | grep Image

# Update to newer version
kubectl set image deployment/webapp webapp=nginx:1.21

# Monitor rollout status
kubectl rollout status deployment/webapp

# Check rollout history
kubectl rollout history deployment/webapp
```

### Rollback Application
```bash
# Rollback to previous version
kubectl rollout undo deployment/webapp

# Check rollout status
kubectl rollout status deployment/webapp

# Rollback to specific revision
kubectl rollout undo deployment/webapp --to-revision=1

# Verify rollback
kubectl describe deployment webapp | grep Image
```

## Exercise 5: Pod Inspection and Debugging

### Pod Details
```bash
# Get detailed pod information
kubectl describe pod <pod-name>

# Check pod YAML
kubectl get pod <pod-name> -o yaml

# Check resource usage
kubectl top pod <pod-name>
```

### Container Interaction
```bash
# Execute commands in pod
kubectl exec -it <pod-name> -- /bin/bash

# Run single command
kubectl exec <pod-name> -- cat /etc/nginx/nginx.conf

# Copy files to/from pod
kubectl cp <pod-name>:/etc/nginx/nginx.conf ./nginx.conf
kubectl cp ./index.html <pod-name>:/usr/share/nginx/html/
```

## Expected Outcomes

After completing these exercises, you should be able to:

1. ✅ Deploy applications using Deployments and Services
2. ✅ Verify pod status and check application logs
3. ✅ Access applications externally using different service types
4. ✅ Scale applications manually up and down
5. ✅ Perform rolling updates and rollbacks
6. ✅ Debug applications using kubectl commands

## Troubleshooting Tips

### Common Issues:

1. **Pods not starting**: Check `kubectl describe pod <pod-name>` for events
2. **Image pull errors**: Verify image name and registry access
3. **Service not accessible**: Check service selector matches pod labels
4. **Resource constraints**: Check node resources with `kubectl top nodes`

### Useful Debug Commands:
```bash
# Check cluster events
kubectl get events --sort-by=.metadata.creationTimestamp

# Check node status
kubectl describe node <node-name>

# Check cluster info
kubectl cluster-info

# Check API resources
kubectl api-resources
```