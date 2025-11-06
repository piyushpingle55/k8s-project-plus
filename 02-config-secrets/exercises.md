# Configuration & Secrets Exercises

## Exercise 1: ConfigMap as Environment Variables

### Step 1: Create and apply ConfigMap
```bash
# Create ConfigMap
kubectl apply -f 01-app-configmap.yaml

# Verify ConfigMap creation
kubectl get configmap app-config
kubectl describe configmap app-config
```

### Step 2: Deploy application with ConfigMap
```bash
# Deploy app with environment variables from ConfigMap
kubectl apply -f 02-app-with-config.yaml

# Verify deployment
kubectl get pods -l app=webapp-config
```

### Step 3: Verify environment variables
```bash
# Get pod name
POD_NAME=$(kubectl get pods -l app=webapp-config -o jsonpath='{.items[0].metadata.name}')

# Check environment variables
kubectl exec -it $POD_NAME -- env | grep -E "APP_|LOG_|DATABASE_"

# Check all ConfigMap values loaded as env vars
kubectl exec -it $POD_NAME -- env | sort
```

## Exercise 2: ConfigMap as Volume Mount

### Step 1: Deploy app with mounted ConfigMap
```bash
# Deploy app with volume-mounted ConfigMap
kubectl apply -f 03-app-with-config-volume.yaml

# Verify deployment
kubectl get pods -l app=webapp-config-volume
```

### Step 2: Examine mounted files
```bash
# Get pod name
POD_NAME=$(kubectl get pods -l app=webapp-config-volume -o jsonpath='{.items[0].metadata.name}')

# List mounted config files
kubectl exec -it $POD_NAME -- ls -la /etc/config/

# Check individual config files
kubectl exec -it $POD_NAME -- cat /etc/config/environment
kubectl exec -it $POD_NAME -- cat /etc/config/log-level
kubectl exec -it $POD_NAME -- cat /etc/config/db-host

# Check app properties file
kubectl exec -it $POD_NAME -- cat /etc/app/application.properties
```

## Exercise 3: Working with Secrets

### Step 1: Create secrets (multiple methods)

#### Method 1: From YAML file
```bash
kubectl apply -f 04-app-secret.yaml
```

#### Method 2: From command line
```bash
# Create secret from literals
kubectl create secret generic manual-secret \
  --from-literal=username=myuser \
  --from-literal=password=mypassword

# Create secret from file
echo -n 'my-secret-data' > secret.txt
kubectl create secret generic file-secret --from-file=secret.txt
rm secret.txt
```

#### Method 3: TLS secret
```bash
# Create TLS secret (using dummy files for demo)
openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
  -keyout tls.key -out tls.crt -subj "/CN=mydomain.com"

kubectl create secret tls tls-secret --cert=tls.crt --key=tls.key

# Cleanup
rm tls.key tls.crt
```

### Step 2: Verify secrets
```bash
# List secrets
kubectl get secrets

# Describe secret (values are hidden)
kubectl describe secret app-secret

# Get secret in YAML format (base64 encoded)
kubectl get secret app-secret -o yaml

# Decode secret values
kubectl get secret app-secret -o jsonpath='{.data.db-username}' | base64 -d
echo
kubectl get secret app-secret -o jsonpath='{.data.db-password}' | base64 -d
echo
```

### Step 3: Deploy app with secrets
```bash
# Deploy app that uses secrets
kubectl apply -f 05-app-with-secret.yaml

# Verify deployment
kubectl get pods -l app=webapp-secret
```

### Step 4: Verify secret usage
```bash
# Get pod name
POD_NAME=$(kubectl get pods -l app=webapp-secret -o jsonpath='{.items[0].metadata.name}')

# Check environment variables from secrets
kubectl exec -it $POD_NAME -- env | grep -E "DB_|API_"

# Check mounted secret files
kubectl exec -it $POD_NAME -- ls -la /etc/secrets/
kubectl exec -it $POD_NAME -- cat /etc/secrets/jwt-token
kubectl exec -it $POD_NAME -- cat /etc/secrets/api-credentials

# Check TLS certificates
kubectl exec -it $POD_NAME -- ls -la /etc/tls/
```

## Exercise 4: Updating ConfigMaps and Secrets

### Step 1: Update ConfigMap
```bash
# Update ConfigMap using patch
kubectl patch configmap app-config -p '{"data":{"app.env":"production","log.level":"error"}}'

# Or update using kubectl edit
kubectl edit configmap app-config

# Verify changes
kubectl get configmap app-config -o yaml
```

### Step 2: Test hot-reload for volume mounts
```bash
# Check current config (volume-mounted app)
POD_NAME=$(kubectl get pods -l app=webapp-config-volume -o jsonpath='{.items[0].metadata.name}')
kubectl exec -it $POD_NAME -- cat /etc/config/environment
kubectl exec -it $POD_NAME -- cat /etc/config/log-level

# Wait a moment and check again (changes should reflect automatically)
sleep 10
kubectl exec -it $POD_NAME -- cat /etc/config/environment
kubectl exec -it $POD_NAME -- cat /etc/config/log-level
```

### Step 3: Force restart for environment variables
```bash
# Environment variables require pod restart to update
kubectl rollout restart deployment/webapp-with-config

# Wait for restart
kubectl rollout status deployment/webapp-with-config

# Verify updated environment variables
POD_NAME=$(kubectl get pods -l app=webapp-config -o jsonpath='{.items[0].metadata.name}')
kubectl exec -it $POD_NAME -- env | grep -E "APP_ENV|LOG_LEVEL"
```

### Step 4: Update secrets
```bash
# Update secret
NEW_PASSWORD=$(echo -n "newpassword123" | base64)
kubectl patch secret app-secret -p "{\"data\":{\"db-password\":\"$NEW_PASSWORD\"}}"

# Restart deployment to pick up new secret
kubectl rollout restart deployment/webapp-with-secret

# Verify updated secret
kubectl rollout status deployment/webapp-with-secret
POD_NAME=$(kubectl get pods -l app=webapp-secret -o jsonpath='{.items[0].metadata.name}')
kubectl exec -it $POD_NAME -- env | grep DB_PASSWORD
```

## Exercise 5: ConfigMap and Secret from Files

### Step 1: Create configuration files
```bash
# Create config file
cat << EOF > app-config.properties
database.url=jdbc:postgresql://localhost:5432/mydb
database.driver=org.postgresql.Driver
cache.enabled=true
cache.size=1000
logging.level=INFO
EOF

# Create multiple config files
mkdir configs
echo "development" > configs/environment
echo "debug" > configs/log-level
echo "10" > configs/max-connections
```

### Step 2: Create ConfigMap from files
```bash
# Create ConfigMap from single file
kubectl create configmap file-config --from-file=app-config.properties

# Create ConfigMap from directory
kubectl create configmap dir-config --from-file=configs/

# Verify ConfigMaps
kubectl get configmap file-config -o yaml
kubectl get configmap dir-config -o yaml

# Cleanup local files
rm app-config.properties
rm -rf configs/
```

### Step 3: Create secret from file
```bash
# Create certificate files (dummy for demo)
echo "dummy-cert-data" > tls.crt
echo "dummy-key-data" > tls.key

# Create secret from files
kubectl create secret generic cert-files \
  --from-file=certificate=tls.crt \
  --from-file=private-key=tls.key

# Verify secret
kubectl get secret cert-files -o yaml

# Cleanup
rm tls.crt tls.key
```

## Expected Outcomes

After completing these exercises, you should be able to:

1. ✅ Create and use ConfigMaps for application configuration
2. ✅ Mount ConfigMaps as environment variables and volumes
3. ✅ Create and manage Secrets for sensitive data
4. ✅ Use Secrets as environment variables and mounted files
5. ✅ Update ConfigMaps and Secrets without redeploying applications
6. ✅ Understand the difference between hot-reload (volumes) and restart-required (env vars)

## Best Practices

### ConfigMap Best Practices:
- Use ConfigMaps for non-sensitive configuration data
- Prefer volume mounts over environment variables for large configs
- Use meaningful names and organize configs logically
- Version your ConfigMaps when necessary

### Secret Best Practices:
- Never store secrets in plain text in YAML files
- Use proper RBAC to restrict secret access
- Consider using external secret management systems
- Rotate secrets regularly
- Use different secret types appropriately (Opaque, TLS, etc.)

## Troubleshooting

### Common Issues:

1. **ConfigMap not found**: Verify ConfigMap exists in correct namespace
2. **Environment variables not updated**: Restart deployment after ConfigMap changes
3. **Volume mount path conflicts**: Check for overlapping mount paths
4. **Secret decoding issues**: Ensure proper base64 encoding

### Debug Commands:
```bash
# Check ConfigMap/Secret existence
kubectl get configmaps,secrets

# Describe for detailed info
kubectl describe configmap <name>
kubectl describe secret <name>

# Check pod environment and mounts
kubectl exec -it <pod> -- env
kubectl exec -it <pod> -- mount | grep config
```